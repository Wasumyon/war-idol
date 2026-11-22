extends Area3D
class_name Fighter
## One participant in a side battle. Big, filmable, and fires Tracers at its
## opponent. Not dangerous to the player.
##   HOLD     - stays put and shoots
##   APPROACH - slowly advances on its opponent
## Filming the fight is good; filming the kill is the biggest payout (Explosion).

enum Behavior { HOLD, APPROACH }

@export var team := 0
@export var team_color := Color(0.62, 0.66, 0.38)
@export var hp := 5
@export var fire_interval := 0.7
@export var tracer_speed := 42.0
@export var type_name: String = "fighter"
@export var value: float = 1.4

@export var behavior: Behavior = Behavior.HOLD
@export var approach_speed := 4.0
@export var stop_distance := 7.0

var rng: RandomNumberGenerator
var target: Fighter
var tier := 2
## A fight is decided by one deciding shot, timed by its BattlePocket so the kill lands in frame.
## Until then ordinary hits wear a fighter down to 1 HP and no further.
var spared := false
## The loser of its fight: its death is held for the deciding shot. kill_eta is the pocket's
## estimate, in seconds, of when that shot lands (INF when unknown).
var doomed := false
var kill_eta := INF
var _cool := 0.0


func _ready() -> void:
	add_to_group("interest")
	add_to_group("fighter")
	_build()
	_cool = rng.randf_range(0.1, fire_interval) if rng != null else randf_range(0.1, fire_interval)


const MODEL := "res://minigames/runner/droneEdited20.glb"
const MODEL_SIZE := 3.6 # the drone model's longest side, in metres (the cubes were 3 m)

var _model: Node3D


## The look: the game's drone model, tinted by team colour (pale olive and orange; never the
## magenta or cyan of the hazard looks). Logic, hitbox and groups are the old fighter's.
func _build() -> void:
	var ps := load(MODEL) as PackedScene
	if ps != null:
		_model = ps.instantiate() as Node3D
		add_child(_model)
		var box := _model_aabb(_model)
		var k := MODEL_SIZE / maxf(0.001, maxf(box.size.x, maxf(box.size.y, box.size.z)))
		_model.scale = Vector3.ONE * k
		_model.position = -(box.position + box.size * 0.5) * k
		_tint_model(_model)
		var ap := _model.get_node_or_null("AnimationPlayer")
		if ap is AnimationPlayer:
			(ap as AnimationPlayer).play("idle")
	else:
		var mesh := MeshInstance3D.new()
		var cube := BoxMesh.new()
		cube.size = Vector3(3.0, 3.0, 3.0)
		mesh.mesh = cube
		mesh.material_override = _team_material()
		add_child(mesh)

	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(3.3, 3.3, 3.3)
	cs.shape = sh
	add_child(cs)


func _team_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = team_color
	mat.emission_enabled = true
	mat.emission = team_color * 0.18
	return mat


func _tint_model(root: Node) -> void:
	for child in root.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var src := mi.get_active_material(i)
			var m := StandardMaterial3D.new()
			if src is BaseMaterial3D:
				m.albedo_texture = (src as BaseMaterial3D).albedo_texture
			m.albedo_color = team_color
			m.emission_enabled = true
			m.emission = team_color * 0.18
			mi.set_surface_override_material(i, m)


## The model's meshes' bounds in the model's own frame (before it is scaled or moved).
static func _model_aabb(root: Node3D) -> AABB:
	var inv := root.global_transform.affine_inverse()
	var acc := AABB()
	var started := false
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var a: AABB = inv * (mi.global_transform * mi.mesh.get_aabb())
		acc = a if not started else acc.merge(a)
		started = true
	return acc


func _physics_process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return

	if behavior == Behavior.APPROACH:
		var to := target.global_position - global_position
		var d := to.length()
		if d > stop_distance:
			global_position += to.normalized() * approach_speed * delta

	_cool -= delta
	if _cool <= 0.0:
		_cool = fire_interval
		_fire()


func _fire() -> void:
	var t := Tracer.new()
	get_parent().add_child(t)
	t.global_position = global_position
	t.target = target
	t.speed = tracer_speed
	t.team_color = team_color


## Fighters whose death is coming soon: the off-screen cue points at these.
func kill_coming() -> bool:
	return doomed and hp <= 2


func take_hit(lethal := false) -> void:
	if spared and not lethal and hp <= 1:
		return
	hp = 0 if lethal else hp - 1
	if spared and not lethal:
		hp = maxi(hp, 1)
	if hp <= 2:
		tier = 3
		value = 3.0
	if hp <= 0:
		_spawn_explosion()
		queue_free()


## The kill: a big, brief, gold point of interest to capture.
func _spawn_explosion() -> void:
	var ex := Explosion.new()
	get_parent().add_child(ex)
	ex.global_position = global_position
