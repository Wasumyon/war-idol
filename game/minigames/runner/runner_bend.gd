class_name RunnerBend extends RefCounted
## Presentation only. All callers pass straight world coordinates.

var cx := 0.0
var cy := 0.0
var scale := 0.0
var cam_z := 0.0


func sample_route(def: RouteDef, distance: float, camera_z: float) -> void:
	cam_z = camera_z
	scale = def.bend_scale
	var phase := fposmod(distance, def.bend_length) / def.bend_length if def.bend_length > 0.0 else 0.0
	cx = def.bend_x.sample(phase) if def.bend_x != null else 0.0
	cy = def.bend_y.sample(phase) if def.bend_y != null else 0.0


func offset(pos: Vector3, camera_z: float) -> Vector3:
	var d := maxf(0.0, camera_z - pos.z)
	return Vector3(cx * d * d, cy * d * d, 0.0) * scale


func visual(pos: Vector3) -> Vector3:
	return pos + offset(pos, cam_z)


func apply_material(material: ShaderMaterial) -> void:
	material.set_shader_parameter("bend_cx", cx)
	material.set_shader_parameter("bend_cy", cy)
	material.set_shader_parameter("bend_scale", scale)
	material.set_shader_parameter("cam_z", cam_z)


static func test_route(stage: RouteDef) -> RouteDef:
	var def := stage.duplicate() as RouteDef
	def.bend_scale = 0.0004
	def.bend_length = 1200.0
	# Separate turns and vertical stretches make the visibility report readable.
	def.bend_x = _curve([0.0, -1.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0])
	def.bend_y = _curve([0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, -1.0, 0.0])
	return def


static func _curve(values: Array) -> Curve:
	var curve := Curve.new()
	curve.min_value = -1.0
	curve.max_value = 1.0
	for i in values.size():
		# Flat tangents give smooth joins, including the loop boundary.
		curve.add_point(Vector2(float(i) / (values.size() - 1), values[i]))
	return curve
