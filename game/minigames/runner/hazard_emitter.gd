extends Area3D
class_name HazardEmitter
## Tall rust tower with magenta glowing parts. Sits IN a lane, is filmable
## (tier 2 -> orange reticle), and fires a single dodge shot (magenta orb)
## straight down its lane at car height.

@export var type_name: String = "emitter"
@export var tier: int = 2
@export var value: float = 2.0
@export var fire_interval: float = 1.4
@export var projectile_speed: float = 52.0

var rng: RandomNumberGenerator
var _cooldown := 0.0
var _player: Node3D


func _ready() -> void:
	add_to_group("interest")
	add_to_group("damaging")
	_build()
	_player = get_tree().get_first_node_in_group("player")
	_cooldown = rng.randf_range(0.3, fire_interval) if rng != null else randf_range(0.3, fire_interval)


func _build() -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(3.2, 7.0, 3.2)
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Hazard.LOOK_OBSTACLE
	mesh.material_override = mat
	add_child(mesh)
	# Glowing parts: a band at the top and the muzzle at car height (y 0.8).
	var glow := Hazard.look_material(Hazard.LOOK_DODGE)
	var band := MeshInstance3D.new()
	var band_box := BoxMesh.new()
	band_box.size = Vector3(3.3, 0.4, 3.3)
	band.mesh = band_box
	band.material_override = glow
	band.position = Vector3(0, 3.0, 0)
	add_child(band)
	var muzzle := MeshInstance3D.new()
	var muzzle_box := BoxMesh.new()
	muzzle_box.size = Vector3(1.2, 0.9, 0.3)
	muzzle.mesh = muzzle_box
	muzzle.material_override = glow
	muzzle.position = Vector3(0, 0.8 - 3.5, 1.65)
	add_child(muzzle)

	var cs := CollisionShape3D.new()
	var sh := SphereShape3D.new()
	sh.radius = 3.0
	cs.shape = sh
	add_child(cs)


func _process(delta: float) -> void:
	if _player == null:
		return
	if global_position.z > _player.global_position.z + 8.0:
		return   # already behind the player: stop firing
	_cooldown -= delta
	if _cooldown <= 0.0:
		_cooldown = fire_interval
		_fire()


func _fire() -> void:
	if not Hazard.has_room(get_tree(), Hazard.GROUP_LETHAL):
		return   # the car-lethal cap is full
	var h := Hazard.new()
	get_parent().add_child(h)
	h.global_position = Vector3(global_position.x, 0.8, global_position.z + 3.5)
	h.velocity = Vector3(0, 0, projectile_speed)
