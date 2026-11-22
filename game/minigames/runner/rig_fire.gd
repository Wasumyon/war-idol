class_name RigFire extends Node3D
## The burning finale's placeholder effect on the player's rig: grey smoke rising and trailing
## behind, small orange flames at the engine. Built from plain particles, no art files.
## The rig drives forward (-z), so the particles are emitted in world space and stream back.

const SMOKE_COLOR := Color(0.32, 0.3, 0.28, 0.55)
const FIRE_COLOR := Color(1.0, 0.55, 0.12, 0.9)


func _ready() -> void:
	add_child(_smoke())
	add_child(_fire())


func _smoke() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Smoke"
	p.amount = 48
	p.lifetime = 1.6
	p.local_coords = false
	p.position = Vector3(0.0, 0.7, 0.6)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.3
	p.direction = Vector3(0.0, 1.0, 0.3)
	p.spread = 25.0
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 3.0
	p.gravity = Vector3(0.0, 0.8, 0.0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.1
	p.scale_amount_curve = _grow_curve()
	p.color = SMOKE_COLOR
	p.color_ramp = _fade(SMOKE_COLOR)
	p.mesh = _quad(0.9)
	return p


func _fire() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Fire"
	p.amount = 32
	p.lifetime = 0.45
	p.local_coords = false
	p.position = Vector3(0.0, 0.55, 0.5)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.35, 0.1, 0.2)
	p.direction = Vector3(0.0, 1.0, 0.0)
	p.spread = 15.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 2.2
	p.gravity = Vector3(0.0, 2.0, 0.0)
	p.scale_amount_min = 0.25
	p.scale_amount_max = 0.5
	p.color = FIRE_COLOR
	p.color_ramp = _fade(FIRE_COLOR, Color(0.9, 0.15, 0.05))
	p.mesh = _quad(0.5)
	return p


func _quad(size: float) -> QuadMesh:
	var mesh := QuadMesh.new()
	mesh.size = Vector2(size, size)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mesh.material = mat
	return mesh


## From `from` to `to`'s colour, fading out. Without `to`, it keeps `from`'s colour.
func _fade(from: Color, to: Variant = null) -> Gradient:
	var end: Color = from if to == null else to
	var g := Gradient.new()
	g.set_color(0, from)
	g.set_color(1, Color(end.r, end.g, end.b, 0.0))
	return g


func _grow_curve() -> Curve:
	var c := Curve.new()
	c.add_point(Vector2(0.0, 0.4))
	c.add_point(Vector2(1.0, 1.0))
	return c
