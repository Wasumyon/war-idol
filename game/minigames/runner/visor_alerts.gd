class_name VisorAlerts extends Control
## The visor's edge markers for off-lane events, drawn over the HUD. Dark military sci-fi, flat
## and thin, never covering the lanes (the lower middle of the screen) or the viewfinder's spot:
##   - the shoulder-sweep warning, in the alert colour (red): a bracket on that side's edge,
##     blinking for the seconds before the beam appears,
##   - the off-screen cue (added in ticket 011 step 5), in the visor's main colour.
## Everything sits on the left or right edge, so the lanes stay clear.

const ALERT_COLOR := Color(1.0, 0.22, 0.16)
const SWEEP_SFX := "res://assets/sfx/sweep_warning.ogg" # sound slot: no file yet, so it stays silent

const SWEEP_Y := 118.0     # the sweep marker's top; the cues sit below it
const SWEEP_SIZE := Vector2(70.0, 64.0)
const EDGE_MARGIN := 8.0

var _sweep_side := 0.0
var _sweep_left := 0.0
var _sweep_total := 1.0
var _sfx: AudioStreamPlayer


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2.ZERO
	size = get_viewport_rect().size


func warn_sweep(side: float, seconds: float) -> void:
	_sweep_side = side
	_sweep_left = seconds
	_sweep_total = maxf(seconds, 0.01)
	if ResourceLoader.exists(SWEEP_SFX):
		if _sfx == null:
			_sfx = AudioStreamPlayer.new()
			_sfx.stream = load(SWEEP_SFX)
			_sfx.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
			add_child(_sfx)
		_sfx.play()
	queue_redraw()


## The sweep marker's rectangle on screen, or an empty rect when none is showing.
func sweep_rect() -> Rect2:
	if _sweep_left <= 0.0:
		return Rect2()
	return _edge_rect(_sweep_side, SWEEP_Y, SWEEP_SIZE)


func _edge_rect(side: float, y: float, size: Vector2) -> Rect2:
	var x := EDGE_MARGIN if side < 0.0 else get_viewport_rect().size.x - EDGE_MARGIN - size.x
	return Rect2(Vector2(x, y), size)


func _process(delta: float) -> void:
	size = get_viewport_rect().size
	if _sweep_left > 0.0:
		_sweep_left = maxf(0.0, _sweep_left - delta)
		queue_redraw()


func _draw() -> void:
	if _sweep_left > 0.0:
		# Blinks faster as the beam nears.
		var progress := 1.0 - _sweep_left / _sweep_total
		var rate := lerpf(3.0, 9.0, progress)
		if fmod((1.0 - progress) * _sweep_total * rate, 1.0) < 0.6:
			_draw_sweep_marker(sweep_rect())


func _draw_sweep_marker(r: Rect2) -> void:
	var inward := 1.0 if _sweep_side < 0.0 else -1.0
	var edge_x := r.position.x if _sweep_side < 0.0 else r.end.x
	var col := ALERT_COLOR
	# A thin bracket hugging the edge, with a chevron pointing at the shoulder.
	draw_line(Vector2(edge_x, r.position.y), Vector2(edge_x, r.end.y), col, 3.0)
	draw_line(Vector2(edge_x, r.position.y), Vector2(edge_x + inward * 22.0, r.position.y), col, 3.0)
	draw_line(Vector2(edge_x, r.end.y), Vector2(edge_x + inward * 22.0, r.end.y), col, 3.0)
	var mid := r.position.y + r.size.y * 0.5
	var tip := Vector2(edge_x - inward * 2.0, mid)
	draw_line(tip, tip + Vector2(inward * 16.0, -12.0), col, 3.0)
	draw_line(tip, tip + Vector2(inward * 16.0, 12.0), col, 3.0)
	var font := ThemeDB.fallback_font
	var label := "SWEEP"
	var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	var tx := edge_x + inward * 4.0 - (0.0 if inward > 0.0 else w)
	draw_string(font, Vector2(tx, r.end.y + 15.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, col)
