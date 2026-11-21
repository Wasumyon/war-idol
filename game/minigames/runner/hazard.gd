extends Area3D
class_name Hazard
## A drone or emitter projectile. One look per action, each used for nothing
## else on screen (provisional colours; tune in a playtest):
##   DODGE  - hot magenta orb, white core, dark shadow dot on the road: hits the CAR
##            (drone YELLOW shots, emitter pellets)
##   DUCK   - electric cyan short horizontal bar, led at the FILMER; car immune
##            (drone CYAN bolts; lasers, beams and blasts share the colour)
##   IGNORE - thin pale white-gold streak, no shadow: sails overhead
##            (drone ORANGE shots)
## Obstacles are dull rust (LOOK_OBSTACLE).
##
## `filmer` marks the duck kind (handled by the streamer hitbox, not the car).

const LOOK_DODGE := Color(1.0, 0.1, 0.65)
const LOOK_DUCK := Color(0.2, 0.95, 1.0)
const LOOK_IGNORE := Color(1.0, 0.93, 0.7)
const LOOK_OBSTACLE := Color(0.45, 0.22, 0.12)
## The player's own things (streamer, hover glow, dash bubble, HUD ready light):
## kept off the three action looks.
const LOOK_PLAYER := Color(0.35, 1.0, 0.4)

## One sound slot per look. No sounds yet: drop a stream in here and every
## thing with that look plays it (a whine for duck threats, a whizz overhead).
const CUE_STREAMS := {
	&"dodge": null,
	&"duck": null,
	&"ignore": null,
}

## The split cap (provisional; tune in a playtest). How many of each look may be
## alive at once, counted separately. Every capped thing joins one of these groups.
const GROUP_LETHAL := &"cap_lethal"      # dodge look: hits the car
const GROUP_OVERHEAD := &"cap_overhead"  # ignore look: passes overhead
const GROUP_DUCK := &"cap_duck"          # duck look: bolts, lasers, beams, blasts
const CAPS := {
	GROUP_LETHAL: 5,
	GROUP_OVERHEAD: 60,   # a performance ceiling only
	GROUP_DUCK: 1,
}

@export var type_name: String = "pellet"
@export var tier: int = 3
@export var value: float = 1.2
@export var filmer: bool = false
@export var bolt: bool = false
@export var overhead: bool = false   # aimed to sail over the car (the ignore look)

var velocity := Vector3(0, 0, 50.0)
var life := 8.0
var _player: Node3D


func _ready() -> void:
	add_to_group("interest")
	add_to_group("damaging")
	if filmer:
		add_to_group("filmer")
	else:
		add_to_group("hazard")
	add_to_group(cap_group())
	_build()
	_player = get_tree().get_first_node_in_group("player")


## Things alive in a cap group, not counting any already queued for deletion.
static func live_count(tree: SceneTree, group: StringName) -> int:
	var n := 0
	for node in tree.get_nodes_in_group(group):
		if not node.is_queued_for_deletion():
			n += 1
	return n


static func has_room(tree: SceneTree, group: StringName) -> bool:
	return live_count(tree, group) < int(CAPS[group])


func cap_group() -> StringName:
	if filmer:
		return GROUP_DUCK
	return GROUP_OVERHEAD if overhead else GROUP_LETHAL


## An emissive material in one of the looks.
static func look_material(color: Color, alpha := 1.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color, alpha)
	mat.emission_enabled = true
	mat.emission = color
	if alpha < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


## Adds the empty sound slot for a look (see CUE_STREAMS).
static func add_cue(node: Node3D, look: StringName) -> AudioStreamPlayer3D:
	var cue := AudioStreamPlayer3D.new()
	cue.name = "Cue"
	cue.stream = CUE_STREAMS[look]
	cue.autoplay = cue.stream != null
	node.add_child(cue)
	return cue


func look() -> StringName:
	if filmer:
		return &"duck"
	return &"ignore" if overhead else &"dodge"


func _add_mesh(m: Mesh, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	add_child(mi)


func _build() -> void:
	match look():
		&"duck":
			# A short bar ACROSS the line of travel, not a rod pointing at you.
			var bar := BoxMesh.new()
			bar.size = Vector3(1.4, 0.22, 0.5)
			_add_mesh(bar, look_material(LOOK_DUCK))
		&"ignore":
			# A thin streak along the line of travel.
			var streak := BoxMesh.new()
			streak.size = Vector3(0.1, 0.1, 2.6)
			var smat := look_material(LOOK_IGNORE, 0.85)
			smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_add_mesh(streak, smat)
		_:
			var ball := SphereMesh.new()
			ball.radius = 0.8
			ball.height = 1.6
			_add_mesh(ball, look_material(LOOK_DODGE, 0.7))
			var core := SphereMesh.new()
			core.radius = 0.36
			core.height = 0.72
			var cmat := look_material(Color(1, 1, 1))
			cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_add_mesh(core, cmat)
			add_child(ShadowDot.new())
	add_cue(self, look())

	var cs := CollisionShape3D.new()
	if bolt:
		var bs := BoxShape3D.new()
		bs.size = Vector3(0.6, 0.6, 3.2)
		cs.shape = bs
	else:
		var sh := SphereShape3D.new()
		sh.radius = 0.9
		cs.shape = sh
	add_child(cs)


func _physics_process(delta: float) -> void:
	if (bolt or overhead) and velocity.length() > 0.01:
		look_at(global_position + velocity.normalized(), Vector3.UP)
	global_position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()
		return

	# Pellets smash solid (tall) obstacles on contact, leaving a blast.
	if not filmer:
		for o in get_tree().get_nodes_in_group("obstacle"):
			if o.flat:
				continue   # low slabs are jumpable, not solid
			if global_position.distance_to(o.global_position) < 2.6:
				var at: Vector3 = o.global_position
				var dead: bool = o.take_hit()
				queue_free()
				if dead:
					o.queue_free()
					# The blast is a duck threat: no room under the cap, no blast.
					if Hazard.has_room(get_tree(), Hazard.GROUP_DUCK):
						var b := Blast.new()
						get_parent().add_child(b)
						b.global_position = at
				return

	if _player != null and global_position.z > _player.global_position.z + 25.0:
		queue_free()


## A dark dot on the road under a dodge shot, so you can read which lane it is
## in. Scripted, so the road-bend pass leaves it alone; it places itself on the
## (bent) road under its shot, after the bend pass has run.
class ShadowDot extends MeshInstance3D:
	var _bend: RunnerBend

	func _ready() -> void:
		var disc := CylinderMesh.new()
		disc.top_radius = 0.75
		disc.bottom_radius = 0.75
		disc.height = 0.02
		mesh = disc
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0, 0, 0, 0.6)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material_override = mat
		cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		process_priority = 101   # after BendVisuals (100)
		var n := get_parent()
		while n != null:
			if "bend" in n and n.bend is RunnerBend:
				_bend = n.bend
				break
			n = n.get_parent()
		_place()

	func _process(_delta: float) -> void:
		_place()

	func _place() -> void:
		var shot := get_parent() as Node3D
		var ground := Vector3(shot.global_position.x, 0.03, shot.global_position.z)
		if _bend != null and _bend.scale != 0.0:
			ground += _bend.offset(ground, _bend.cam_z)
		global_transform = Transform3D(Basis.IDENTITY, ground)
