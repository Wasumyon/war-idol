class_name FinaleSubtitles extends Control
## The finale's lines as subtitles low on the screen, centred, in the visor colour: under the
## lanes' far end, clear of the HUD corners, readable while the player is still dodging.
## One line at a time, spread over the finale; the last one stays until the card.

const FONT_SIZE := 17
const BOTTOM_MARGIN := 52.0
const HEIGHT := 56.0

var color := Color(0.45, 1.0, 0.55)
var shown_lines: Array[String] = [] # every line shown so far, for tests
var _lines: Array = []
var _length := 0.0
var _t := 0.0
var _label: Label


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.anchor_left = 0.1
	_label.anchor_right = 0.9
	_label.anchor_top = 1.0
	_label.anchor_bottom = 1.0
	_label.offset_top = -BOTTOM_MARGIN - HEIGHT
	_label.offset_bottom = -BOTTOM_MARGIN
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_label.add_theme_constant_override("shadow_offset_x", 2)
	_label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(_label)
	visible = false


## Plays `lines` over `length` seconds (the finale's world seconds).
func start(lines: Array, length: float) -> void:
	_lines = lines.duplicate()
	_length = maxf(length, 0.01)
	_t = 0.0
	shown_lines.clear()
	_label.add_theme_color_override("font_color", color)
	_label.text = ""
	visible = not _lines.is_empty()
	_show_due()


func tick(delta: float) -> void:
	if not visible:
		return
	_t += delta
	_show_due()


func _show_due() -> void:
	if _lines.is_empty():
		return
	# Spread the lines across the first 85% of the finale.
	var due := mini(_lines.size(), int(floor(_t / (_length * 0.85) * _lines.size())) + 1)
	while shown_lines.size() < due:
		shown_lines.append(str(_lines[shown_lines.size()]))
	_label.text = shown_lines[-1]
