class_name RevUpChat extends Control
## Chat lines that scroll during the rev-up, in the top-left corner over the sky, clear of the
## lanes and the aim spots. They double as the briefing for the route and the controls.
## Amounts never show in the run (they are only on the phone). The lines are placeholders
## from RouteDef.rev_up_lines; Wesley writes the real ones.

const SIZE := Vector2(320.0, 136.0)
const POS := Vector2(16.0, 100.0)
const VISIBLE_LINES := 6
const TEXT_COLOR := Color(0.82, 0.92, 0.84)
const FADE_OUT := 0.6

var _lines: Array[String] = []
var _shown := 0
var _length := 0.0
var _t := 0.0
var _done_t := -1.0
var _label: Label


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = POS
	size = SIZE
	var back := ColorRect.new()
	back.color = Color(0.0, 0.03, 0.01, 0.4)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.size = SIZE
	add_child(back)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.position = Vector2(6.0, 4.0)
	_label.size = SIZE - Vector2(12.0, 8.0)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.clip_text = true
	_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_label.add_theme_font_size_override("font_size", 12)
	_label.add_theme_color_override("font_color", TEXT_COLOR)
	_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	add_child(_label)
	visible = false


## Shows the lines one after another across the first 85% of `length` seconds.
func start(lines: Array[String], length: float) -> void:
	_lines = lines.duplicate()
	_length = maxf(length, 0.01)
	_t = 0.0
	_shown = 0
	_done_t = -1.0
	_label.text = ""
	modulate.a = 1.0
	visible = not _lines.is_empty()


## Called when the rev-up ends: the box fades out.
func finish() -> void:
	_done_t = 0.0


func tick(delta: float) -> void:
	if not visible:
		return
	if _done_t >= 0.0:
		_done_t += delta
		modulate.a = clampf(1.0 - _done_t / FADE_OUT, 0.0, 1.0)
		if _done_t >= FADE_OUT:
			visible = false
		return
	_t += delta
	var due := mini(_lines.size(), int(floor(_t / (_length * 0.85) * _lines.size())) + 1)
	if due > _shown:
		_shown = due
		var from := maxi(0, _shown - VISIBLE_LINES)
		_label.text = "\n".join(_lines.slice(from, _shown))
