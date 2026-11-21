class_name RouteLock extends Node3D
## The ROUTE LOCKED overlay: the AR visor look, dark military sci-fi (Alien, not neon), one
## main colour. It never covers the lanes or the aim spots:
##   - the lane lines draw in from the rig forward and glow in the visor colour (the lines
##     are run.tscn's own LaneLines; this drives their shader),
##   - small X's mark a grid on both shoulders, outside the five lanes,
##   - a floating "ROUTE LOCKED" stays with the rig, up in the sky; it blinks three times
##     and fades, all before the run starts.
## During a run, an edge bump flashes the X's and the text on that side (flash()).
## The colour is a parameter (set_color), so a setpiece can use the alert colour. Whether the
## lock is real or only the visor text is open: nothing here depends on the answer.

const SHADER := preload("res://minigames/runner/route_lock.gdshader")

const SHOULDER_GAP := [3.0, 7.0, 11.0]   # metres beyond the outer lane edge, per X column
const ROW_SPACING := 10.0
const ROWS := 15
const X_SIZE := 3.2
const X_WIDTH := 0.4
const REACH := 150.0          # how far ahead the X's draw in
const LANE_REACH := 700.0     # lane lines draw to the horizon, so nothing pops at the end
const STRENGTH_REV := 0.75    # X brightness during the rev-up
const STRENGTH_RUN := 0.22    # and in a run
const FLASH_TIME := 0.4
const FLASH_SHIFT := 7.0      # the text slides this far toward the bumped side
const SETTLE_TIME := 0.6
const TEXT_UP := 9.0          # in the sky above the lanes: clear of the lanes and aim spots
const TEXT_AHEAD := -20.0
const BLINKS := 3
const TEXT_START := 0.45      # fractions of the rev-up in which the text blinks and fades
const TEXT_END := 0.92

var lock_color := Color(0.45, 1.0, 0.55)
var x_material: ShaderMaterial

var _player: Node3D
var _lane_material: ShaderMaterial
var _grid: MultiMeshInstance3D
var _label: Label3D
var _settle := -1.0
var _progress := 0.0
var _text_alpha := 0.0
var _flash_left := 0.0
var _flash_right := 0.0
var _flash_text := 0.0
var _flash_side := 0
var _strength := 0.0


func setup(player: Node3D, lane_material: ShaderMaterial, color: Color) -> void:
	_player = player
	_lane_material = lane_material
	lock_color = color
	_build_grid()
	_build_label()
	set_color(color)
	set_steady()


func set_color(color: Color) -> void:
	lock_color = color
	if x_material != null:
		x_material.set_shader_parameter("lock_color", color)
	if _lane_material != null:
		_lane_material.set_shader_parameter("lock_color", color)
	if _label != null:
		_label.modulate = Color(color, _label.modulate.a)


## No rev-up (a debug start_t, say): the lines are drawn, the X's sit dim.
func set_steady() -> void:
	_settle = -1.0
	_strength = STRENGTH_RUN
	_text_alpha = 0.0
	x_material.set_shader_parameter("reveal_len", REACH)
	_apply_lanes(-1.0, 0.0)


func begin_rev_up() -> void:
	_settle = -1.0
	set_progress(0.0)


## p is how far through the rev-up we are, 0 to 1.
func set_progress(p: float) -> void:
	_progress = clampf(p, 0.0, 1.0)
	var lanes := _ease(clampf(_progress / 0.6, 0.0, 1.0))
	_apply_lanes(lanes * LANE_REACH, 1.0)
	var grid := clampf((_progress - 0.2) / 0.4, 0.0, 1.0)
	x_material.set_shader_parameter("reveal_len", grid * REACH)
	_strength = STRENGTH_REV
	_text_alpha = text_alpha(_progress)


## The rev-up is over: the glow settles back and the X's dim to their steady brightness.
func finish() -> void:
	_settle = 0.0
	_text_alpha = 0.0
	x_material.set_shader_parameter("reveal_len", REACH)


## The text's alpha at rev-up progress p: three blinks across the window, the last one fading.
static func text_alpha(p: float) -> float:
	if p < TEXT_START or p >= TEXT_END:
		return 0.0
	var u := (p - TEXT_START) / (TEXT_END - TEXT_START) * float(BLINKS)
	var k := int(floor(u))
	var frac := u - float(k)
	if frac >= 0.6:
		return 0.0
	if k >= BLINKS - 1:
		return 1.0 - frac / 0.6
	return 1.0


## An edge bump: flash the X's and the lock text near that edge (-1 left, +1 right).
func flash(side: int) -> void:
	_flash_side = side
	_flash_text = 1.0
	if side < 0:
		_flash_left = 1.0
	else:
		_flash_right = 1.0


func _process(delta: float) -> void:
	if _player == null:
		return
	var pz := _player.global_position.z
	_grid.global_position = Vector3(0.0, 0.0, floorf(pz / ROW_SPACING) * ROW_SPACING)
	var step := delta / FLASH_TIME
	_flash_left = maxf(0.0, _flash_left - step)
	_flash_right = maxf(0.0, _flash_right - step)
	_flash_text = maxf(0.0, _flash_text - step)
	if _settle >= 0.0:
		_settle += delta
		var k := clampf(_settle / SETTLE_TIME, 0.0, 1.0)
		_strength = lerpf(STRENGTH_REV, STRENGTH_RUN, k)
		_apply_lanes(LANE_REACH, 1.0 - k)
		if k >= 1.0:
			_settle = -1.0
			_apply_lanes(-1.0, 0.0)
	x_material.set_shader_parameter("strength", _strength)
	x_material.set_shader_parameter("reveal_origin_z", pz)
	x_material.set_shader_parameter("flash_left", _flash_left * 0.8)
	x_material.set_shader_parameter("flash_right", _flash_right * 0.8)
	x_material.set_shader_parameter("time_s", Time.get_ticks_msec() * 0.001)
	_lane_material.set_shader_parameter("reveal_origin_z", pz)
	var alpha := maxf(_text_alpha, _flash_text)
	_label.modulate = Color(lock_color, alpha)
	_label.visible = alpha > 0.01
	var shift := 0.0
	if _flash_text > _text_alpha:
		shift = float(_flash_side) * FLASH_SHIFT * _flash_text
	_label.global_position = _player.global_position + Vector3(shift, TEXT_UP, TEXT_AHEAD)


## The shader reads the bend the run already samples.
func apply_bend(bend: RunnerBend) -> void:
	bend.apply_material(x_material)


func _apply_lanes(reveal_len: float, lock_mix: float) -> void:
	_lane_material.set_shader_parameter("reveal_len", reveal_len)
	_lane_material.set_shader_parameter("lock_mix", lock_mix)


func _ease(t: float) -> float:
	return t * t * (3.0 - 2.0 * t)


## The x of every X column, both shoulders: always outside the lanes.
static func shoulder_xs() -> Array[float]:
	var xs: Array[float] = []
	var edge: float = GameState.lane_count * GameState.lane_width * 0.5
	for gap: float in SHOULDER_GAP:
		xs.append(-(edge + gap))
		xs.append(edge + gap)
	return xs


func _build_grid() -> void:
	x_material = ShaderMaterial.new()
	x_material.shader = SHADER
	x_material.set_shader_parameter("reveal_len", 0.0)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = _x_mesh()
	var xs := shoulder_xs()
	multi.instance_count = ROWS * xs.size()
	var i := 0
	for row in ROWS:
		for x in xs:
			multi.set_instance_transform(i, Transform3D(Basis(), Vector3(x, 0.0, float(1 - row) * ROW_SPACING)))
			i += 1
	_grid = MultiMeshInstance3D.new()
	_grid.multimesh = multi
	_grid.material_override = x_material
	_grid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_grid.extra_cull_margin = 600.0 # bend displacement is invisible to CPU culling
	add_child(_grid)


## An X lying flat on the ground: two crossed bars.
func _x_mesh() -> ArrayMesh:
	var verts := PackedVector3Array()
	var indices := PackedInt32Array()
	for angle in [PI * 0.25, -PI * 0.25]:
		var base := verts.size()
		for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var p := Vector2(corner.x * X_SIZE * 0.5, corner.y * X_WIDTH * 0.5).rotated(angle)
			verts.append(Vector3(p.x, 0.06, p.y))
		indices.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _build_label() -> void:
	_label = Label3D.new()
	_label.text = "[ ROUTE LOCKED ]"
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Consolas", "Lucida Console", "Courier New", "monospace"])
	font.font_weight = 700
	_label.font = font
	_label.font_size = 64
	_label.pixel_size = 0.045
	_label.outline_size = 10
	_label.outline_modulate = Color(0.0, 0.05, 0.02, 0.85)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.shaded = false
	_label.double_sided = true
	_label.modulate = Color(lock_color, 0.0)
	_label.visible = false
	_label.top_level = true
	add_child(_label)
