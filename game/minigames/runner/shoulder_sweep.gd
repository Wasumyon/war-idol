class_name ShoulderSweep extends Node3D
## A shoulder sweep, stage one (the safe show): a powerful beam burns down one shoulder of the
## road, travelling along it towards the rig like the road-wide laser does. It spans x_min..x_max
## from the road's centre line (just outside the five lanes, out past the battle pockets), and
## destroys every Fighter it touches, so the fighters explode normally (a tier-4 kill to film).
##
## It can never hit the player or the car: it has no collision shape and joins no damaging group,
## so nothing in the game reads it as a threat, and its x range stays off the lanes. Its look is
## its own: a white-hot core in an amber halo, bigger and brighter than the duck laser, and it
## never uses the dodge (magenta) or duck (cyan) colour. A later stage can aim it at a lane by
## setting x_min and x_max before it is added.

const CORE_COLOR := Color(1.0, 0.97, 0.88)
const HALO_COLOR := Color(1.0, 0.62, 0.12)

@export var side := 1.0           # +1 right shoulder, -1 left
@export var x_min := 12.0         # metres from the road's centre line, on its side
@export var x_max := 80.0
@export var speed := 42.0
@export var thickness := 2.4      # along the road: what burns when it passes

var _player: Node3D
var _prev_z := 0.0


func _ready() -> void:
	add_to_group("sweep")
	_player = get_tree().get_first_node_in_group("player")
	_prev_z = global_position.z
	_build()


func _build() -> void:
	var width := x_max - x_min
	var centre := side * (x_min + x_max) * 0.5
	var core := MeshInstance3D.new()
	var core_box := BoxMesh.new()
	core_box.size = Vector3(width, 0.7, 0.9)
	core.mesh = core_box
	var core_mat := StandardMaterial3D.new()
	core_mat.albedo_color = CORE_COLOR
	core_mat.emission_enabled = true
	core_mat.emission = CORE_COLOR
	core_mat.emission_energy_multiplier = 4.0
	core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core.material_override = core_mat
	core.position = Vector3(centre, 1.6, 0.0)
	add_child(core)

	var halo := MeshInstance3D.new()
	var halo_box := BoxMesh.new()
	halo_box.size = Vector3(width, 3.4, thickness * 1.6)
	halo.mesh = halo_box
	var halo_mat := StandardMaterial3D.new()
	halo_mat.albedo_color = Color(HALO_COLOR.r, HALO_COLOR.g, HALO_COLOR.b, 0.55)
	halo_mat.emission_enabled = true
	halo_mat.emission = HALO_COLOR
	halo_mat.emission_energy_multiplier = 2.0
	halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	halo_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	halo.material_override = halo_mat
	halo.position = Vector3(centre, 1.6, 0.0)
	add_child(halo)


## True if this x is under the beam (on its shoulder, between x_min and x_max).
func covers_x(x: float) -> bool:
	var d := (x - global_position.x) * side
	return d >= x_min and d <= x_max


func _physics_process(delta: float) -> void:
	global_position.z += speed * delta
	# Everything the beam passed over this frame, in z, burns: swept, so a fast beam skips nothing.
	var z0 := _prev_z - thickness * 0.5
	var z1 := global_position.z + thickness * 0.5
	_prev_z = global_position.z
	for f in get_tree().get_nodes_in_group("fighter"):
		var fighter := f as Fighter
		if fighter == null or fighter.is_queued_for_deletion():
			continue
		var p := fighter.global_position
		if p.z >= z0 and p.z <= z1 and covers_x(p.x):
			fighter.take_hit(true)
	if _player != null and global_position.z > _player.global_position.z + 25.0:
		queue_free()
