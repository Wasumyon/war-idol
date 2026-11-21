extends Area3D
class_name Laser
## Filmer-targeting beam (the duck look: electric cyan). Spans the road at streamer height and
## travels toward the player. The CAR is immune - only the standing streamer is
## hit, and ducking drops them below the beam. Duck to survive.

@export var speed := 42.0
@export var width := 28.0

var _player: Node3D


func _ready() -> void:
	add_to_group("damaging")
	add_to_group("filmer")
	add_to_group(Hazard.GROUP_DUCK)
	_build()
	_player = get_tree().get_first_node_in_group("player")


func _build() -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(width, 0.35, 1.4)
	mesh.mesh = box
	mesh.material_override = Hazard.look_material(Hazard.LOOK_DUCK)
	add_child(mesh)
	Hazard.add_cue(self, &"duck")

	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(width, 0.5, 1.6)
	cs.shape = sh
	add_child(cs)


func _physics_process(delta: float) -> void:
	position.z += speed * delta
	if _player != null and global_position.z > _player.global_position.z + 25.0:
		queue_free()
