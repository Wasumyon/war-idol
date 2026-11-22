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

# The off-screen cue (base version): a ring and arrow on the left or right edge, pointing at a
# big kill that is off screen. UPGRADE: set CUE_ALL_EVENTS in a later ticket to extend it to
# more events (everything off screen); today only a fighter about to die and tier-4 events.
const CUE_ALL_EVENTS := false
const CUE_SFX := "res://assets/sfx/cue_blip.ogg" # sound slot: no file yet, so it stays silent
const MAX_CUES := 2
const CUE_SIZE := Vector2(56.0, 56.0)
const CUE_SLOTS := [212.0, 282.0, 352.0, 422.0] # y positions: below the sweep marker, off the lanes
const CUE_NEAR_ETA := 4.0 # seconds: blinking speeds up from here to the kill

## The lanes on screen, as fractions of the viewport (lower middle). Cues never touch it.
static func lane_area(view: Vector2) -> Rect2:
	return Rect2(view.x * 0.27, view.y * 0.50, view.x * 0.46, view.y * 0.50)

var _sweep_side := 0.0
var _sweep_left := 0.0
var _sweep_total := 1.0
var _sfx: AudioStreamPlayer
var _cue_sfx: AudioStreamPlayer
var cue_color := Color(0.45, 1.0, 0.55) # the visor's main colour (run.gd sets the route's lock colour)
var cues: Array[Dictionary] = []        # what is showing: {rect, side, eta}
var _cue_clock := 0.0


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


## The off-screen events worth a cue: a fighter whose kill is coming, and tier-4 events.
func cue_subjects() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for n in get_tree().get_nodes_in_group("interest"):
		if n.is_queued_for_deletion():
			continue
		if n is Fighter and (n as Fighter).kill_coming():
			out.append(n)
		elif n is Explosion or (CUE_ALL_EVENTS and n is Area3D):
			out.append(n)
	return out


## Works out which cues show: only subjects that are off screen, at most two, soonest first, on
## the edge they lie towards, never over the lanes or the viewfinder (the mouse) or each other.
func compute_cues(cam: Camera3D, view: Vector2, mouse: Vector2, subjects: Array[Node3D]) -> Array[Dictionary]:
	var cand: Array[Dictionary] = []
	for n in subjects:
		var gp := n.global_position
		var on_screen := false
		var side := 1.0 if gp.x >= cam.global_position.x else -1.0
		if not cam.is_position_behind(gp):
			var sp := cam.unproject_position(gp)
			on_screen = Rect2(Vector2.ZERO, view).has_point(sp)
			side = 1.0 if sp.x >= view.x * 0.5 else -1.0
		if on_screen:
			continue
		var eta := 0.0
		if n is Fighter:
			eta = (n as Fighter).kill_eta
		cand.append({"eta": eta if is_finite(eta) else 99.0, "side": side})
	cand.sort_custom(func(a, b): return a.eta < b.eta)
	var out: Array[Dictionary] = []
	var lanes := lane_area(view)
	var avoid := Rect2(mouse - Vector2(70.0, 50.0), Vector2(140.0, 100.0))
	for c in cand:
		if out.size() >= MAX_CUES:
			break
		for y: float in CUE_SLOTS:
			var r := _edge_rect(c.side, y, CUE_SIZE)
			var clash := r.intersects(lanes) or r.intersects(avoid) or r.intersects(sweep_rect())
			for o in out:
				clash = clash or r.intersects((o.rect as Rect2).grow(6.0))
			if not clash:
				out.append({"rect": r, "side": c.side, "eta": c.eta})
				break
	return out


func _process(delta: float) -> void:
	size = get_viewport_rect().size
	var cam := get_viewport().get_camera_3d()
	var before := cues.size()
	cues = compute_cues(cam, size, get_viewport().get_mouse_position(), cue_subjects()) if cam != null else []
	_cue_clock += delta
	if cues.size() > before and ResourceLoader.exists(CUE_SFX):
		if _cue_sfx == null:
			_cue_sfx = AudioStreamPlayer.new()
			_cue_sfx.stream = load(CUE_SFX)
			_cue_sfx.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
			add_child(_cue_sfx)
		_cue_sfx.play()
	queue_redraw()
	if _sweep_left > 0.0:
		_sweep_left = maxf(0.0, _sweep_left - delta)
		queue_redraw()


func _draw() -> void:
	for c in cues:
		# Blinks faster as the kill nears.
		var eta: float = minf(c.eta, CUE_NEAR_ETA)
		var rate := lerpf(10.0, 2.0, eta / CUE_NEAR_ETA)
		if fmod(_cue_clock * rate, 1.0) < 0.6:
			_draw_cue(c.rect, c.side)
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


func _draw_cue(r: Rect2, side: float) -> void:
	var centre := r.get_center()
	draw_arc(centre, r.size.x * 0.5 - 3.0, 0.0, TAU, 32, cue_color, 2.5)
	# An arrow towards the edge the event lies beyond.
	var d := side
	draw_line(centre + Vector2(-10.0 * d, 0.0), centre + Vector2(10.0 * d, 0.0), cue_color, 3.0)
	draw_line(centre + Vector2(10.0 * d, 0.0), centre + Vector2(2.0 * d, -9.0), cue_color, 3.0)
	draw_line(centre + Vector2(10.0 * d, 0.0), centre + Vector2(2.0 * d, 9.0), cue_color, 3.0)
