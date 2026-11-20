extends Node3D
## Draws the lane divider lines from GameState's lane geometry, so the road markings
## can never drift from where the car drives and obstacles spawn.

var material: ShaderMaterial


func _ready() -> void:
	material = ShaderMaterial.new()
	material.shader = preload("res://minigames/runner/ground.gdshader")
	material.set_shader_parameter("lane_line", true)
	var lw: float = GameState.lane_width
	for i in range(1, GameState.lane_count):
		var x: float = GameState.lane_x(i) - lw * 0.5
		var m := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.12, 0.02, 1200.0)
		box.subdivide_depth = 599 # 2 m strips, aligned with the follow-plane.
		m.mesh = box
		m.material_override = material
		m.extra_cull_margin = 600.0 # Vertex displacement is invisible to CPU culling.
		add_child(m)
		m.position = Vector3(x, 0.02, 0.0)
