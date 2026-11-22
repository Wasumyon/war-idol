class_name GrazeTag extends Control
## The visor's GRAZE tag: a short phosphor-green readout beside the rig with the chain count. It
## sits just outside the lanes (the lower middle of the screen belongs to the road), on the side
## the graze happened, rises a little and fades. Real time: slow motion does not stretch it.

const LIFE := 0.9
const RISE := 22.0
const FONT_SIZE := 22
const SFX := "res://assets/sfx/graze.ogg" # sound slot: no file yet, so it stays silent

var color := Color(0.45, 1.0, 0.55)
var text := ""
var side := 1
var age := LIFE   # at LIFE the tag is gone
var _sfx: AudioStreamPlayer
var _last_us := 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2.ZERO
	size = get_viewport_rect().size
	_last_us = Time.get_ticks_usec()


func show_graze(chain_count: int, from_side: int) -> void:
	text = "[ GRAZE ]" if chain_count <= 1 else "[ GRAZE x%d ]" % chain_count
	side = from_side
	age = 0.0
	if ResourceLoader.exists(SFX):
		if _sfx == null:
			_sfx = AudioStreamPlayer.new()
			_sfx.stream = load(SFX)
			_sfx.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
			add_child(_sfx)
		_sfx.play()
	queue_redraw()


func visible_now() -> bool:
	return age < LIFE


## Where the tag's top-left sits at its start: outside the lane area, level with the rig.
func anchor() -> Vector2:
	var view := get_viewport_rect().size
	var lanes := VisorAlerts.lane_area(view)
	var w := 190.0
	var x := lanes.end.x + 10.0 if side >= 0 else lanes.position.x - 10.0 - w
	return Vector2(x, view.y * 0.64)


func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var real := clampf(float(now - _last_us) / 1.0e6, 0.0, 0.1)
	_last_us = now
	if age < LIFE:
		age += real
		queue_redraw()


func _draw() -> void:
	if age >= LIFE:
		return
	var k := age / LIFE
	var a := 1.0 - k * k
	var p := anchor() - Vector2(0.0, RISE * k)
	var font := ThemeDB.fallback_font
	draw_string(font, p + Vector2(1, 1), text, HORIZONTAL_ALIGNMENT_LEFT, 190.0, FONT_SIZE, Color(0, 0, 0, 0.6 * a))
	draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, 190.0, FONT_SIZE, Color(color, a))
