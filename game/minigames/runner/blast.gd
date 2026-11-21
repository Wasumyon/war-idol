extends Area3D
class_name Blast
## Explosion left when a projectile destroys a solid obstacle. Damages the
## FILMER only (duck to survive) - the car is immune - and is filmable as
## spectacle.

@export var type_name: String = "blast"
@export var tier: int = 3
@export var value: float = 1.5
@export var life := 0.5

## It grows over its life. The hit sphere is capped at about one lane
## (HIT_RADIUS_MAX at full size); the art is a little bigger.
const GROWTH := 2.5          # scale gained per second
const HIT_RADIUS_MAX := 1.8
const ART_RADIUS := 1.0      # at scale 1

var _t := 0.0
var _mesh: MeshInstance3D
var _shape: SphereShape3D
var _full_scale := 1.0


func _ready() -> void:
	add_to_group("interest")
	add_to_group("damaging")
	add_to_group("filmer")
	add_to_group(Hazard.GROUP_DUCK)
	_full_scale = 1.0 + life * GROWTH
	_build()


func _build() -> void:
	var mesh := MeshInstance3D.new()
	_mesh = mesh
	var ball := SphereMesh.new()
	ball.radius = ART_RADIUS
	ball.height = ART_RADIUS * 2.0
	mesh.mesh = ball
	mesh.material_override = Hazard.look_material(Hazard.LOOK_DUCK)
	add_child(mesh)
	Hazard.add_cue(self, &"duck")

	var cs := CollisionShape3D.new()
	_shape = SphereShape3D.new()
	cs.shape = _shape
	add_child(cs)
	_grow()


## The hit radius now: grows with the art, reaching HIT_RADIUS_MAX at full size.
func hit_radius() -> float:
	return _shape.radius


func _grow() -> void:
	var s := 1.0 + _t * GROWTH
	_mesh.scale = Vector3.ONE * s   # the art scales; the root does not
	_shape.radius = minf(HIT_RADIUS_MAX, HIT_RADIUS_MAX * s / _full_scale)


func _physics_process(delta: float) -> void:
	_t += delta
	life -= delta
	_grow()
	if life <= 0.0:
		queue_free()
