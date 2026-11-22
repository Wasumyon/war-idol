extends CharacterBody3D
## The narrator on foot. A capsule stand-in: the Visual node is what the modeller replaces.
##
## Walking is silent. Shift sprints: faster, the only footstep noise, and it drains stamina.
## There is no crouch key: he crouches by himself beside or inside low cover
## (docs/stealth_spec.md §3).

const L := preload("res://minigames/stealth/layers.gd")
const Draw := preload("res://minigames/stealth/draw.gd")
const StealthNoise := preload("res://minigames/stealth/noise.gd")

@export_group("Movement")
@export var walk_speed := 4.5
@export var crouch_speed := 2.0
@export var sprint_speed := 7.0
@export var acceleration := 30.0
@export var turn_speed := 12.0
@export var gravity := 20.0
@export_group("Stamina")
## Seconds of sprint in a full bar.
@export var stamina_max := 3.0
## Seconds of sprint regained per second while walking.
@export var stamina_refill_walk := 1.5
## Seconds of sprint regained per second while standing still or crouched.
@export var stamina_refill_rest := 3.0
## Once the bar runs dry he can't sprint again until it is back to this fraction.
@export_range(0.0, 1.0) var sprint_resume_fraction := 1.0
@export_group("Crouch")
## He crouches when low cover is within this distance of his centre, around his feet.
@export var cover_reach := 0.6
@export_group("Footsteps")
## How far his sprinting footsteps carry. A guard hears them inside this and inside his own
## hearing range. Walking and crouching are silent.
@export var sprint_noise_radius := 4.0
@export_group("Body")
@export var stand_height := 1.7
@export var crouch_height := 1.0

var crouched := false
var sprinting := false
## Seconds of sprint left.
var stamina := 0.0
## The bar ran dry: no sprint until it refills.
var exhausted := false
## The camera's yaw, so that W is always up the screen. Set by the segment root.
var move_yaw := 0.0
var frozen := false

var _cover_probe := PhysicsShapeQueryParameters3D.new()
var _blink_left := 0.0
## The red dashed outline his sprinting footsteps carry to.
var _noise_outline: MeshInstance3D

@onready var _collision: CollisionShape3D = $Collision
@onready var _visual: Node3D = $Visual


func _ready() -> void:
	stamina = stamina_max
	var sphere := SphereShape3D.new()
	sphere.radius = cover_reach
	_cover_probe.shape = sphere
	_cover_probe.collision_mask = L.COVER
	_cover_probe.exclude = [get_rid()]
	_noise_outline = Draw.mesh_instance(
		Draw.ring_mesh(sprint_noise_radius, 0.1, 64, 20), Draw.flat_material(StealthNoise.OUTLINE_COLOR))
	_noise_outline.position.y = 0.07
	_noise_outline.visible = false
	add_child(_noise_outline)


func _physics_process(delta: float) -> void:
	var input := Vector2.ZERO
	if not frozen:
		input = Input.get_vector(&"stealth_left", &"stealth_right", &"stealth_up", &"stealth_down")
	_set_crouched(is_in_low_cover())
	var dir := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, move_yaw)
	var wants_sprint := not frozen and Input.is_action_pressed(&"stealth_sprint")
	sprinting = wants_sprint and not crouched and not exhausted and dir.length_squared() > 0.01
	var speed := walk_speed
	if crouched:
		speed = crouch_speed
	elif sprinting:
		speed = sprint_speed
	var target := dir * speed
	velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= gravity * delta
	move_and_slide()
	_update_stamina(delta, dir.length_squared() > 0.01)
	_noise_outline.visible = footstep_radius() > 0.0
	if _blink_left > 0.0:
		_blink_left = maxf(_blink_left - delta, 0.0)
		_visual.visible = _blink_left <= 0.0 or fmod(_blink_left, 0.2) < 0.12
	if dir.length_squared() > 0.01:
		_visual.rotation.y = lerp_angle(
			_visual.rotation.y, atan2(-dir.x, -dir.z), minf(turn_speed * delta, 1.0))


func is_moving() -> bool:
	return Vector2(velocity.x, velocity.z).length() > 0.5


## 0 unless he is sprinting.
func footstep_radius() -> float:
	return sprint_noise_radius if sprinting and is_moving() else 0.0


## 0..1, for the HUD bar.
func stamina_fraction() -> float:
	return stamina / stamina_max if stamina_max > 0.0 else 0.0


## Beside or inside low cover: a crate row, a barrier, or a zone the map marks as a bush.
func is_in_low_cover() -> bool:
	_cover_probe.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP * 0.4)
	if not get_world_3d().direct_space_state.intersect_shape(_cover_probe, 1).is_empty():
		return true
	for zone in get_tree().get_nodes_in_group(&"stealth_zone"):
		if zone.get(&"crouch_here") and zone.contains(global_position):
			return true
	return false


## The point a guard's line of sight is tested against.
func sight_point() -> Vector3:
	return global_position + Vector3.UP * (crouch_height if crouched else stand_height) * 0.7


func teleport(pos: Vector3) -> void:
	global_position = pos
	velocity = Vector3.ZERO
	reset_physics_interpolation()


## He blinks for this long (hurt and invulnerable). 0 stops it.
func blink(time: float) -> void:
	_blink_left = time
	if time <= 0.0:
		_visual.visible = true


## Shown half-transparent while nothing can see him (a concealment patch).
func set_concealed(on: bool) -> void:
	for child in _visual.get_children():
		if child is GeometryInstance3D:
			child.transparency = 0.6 if on else 0.0


func _update_stamina(delta: float, moving: bool) -> void:
	if sprinting:
		stamina = maxf(stamina - delta, 0.0)
		if stamina <= 0.0:
			exhausted = true
			sprinting = false
		return
	var refill := stamina_refill_rest if crouched or not moving else stamina_refill_walk
	stamina = minf(stamina + refill * delta, stamina_max)
	if exhausted and stamina >= stamina_max * sprint_resume_fraction:
		exhausted = false


func _set_crouched(on: bool) -> void:
	if on == crouched:
		return
	crouched = on
	var height := crouch_height if on else stand_height
	(_collision.shape as CapsuleShape3D).height = height
	_collision.position.y = height * 0.5
	_visual.scale.y = height / stand_height
