class_name BailRing extends Control
## While the bail-out key is held: a small ring filling in the visor colour, and what it does.
## Low centre, above the finale subtitles' place.

const RADIUS := 16.0
const WIDTH := 4.0
const BOTTOM := 132.0

var color := Color(0.45, 1.0, 0.55)
var progress := 0.0
var key_name := "B"
var _label: Label


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.anchor_left = 0.5
	_label.anchor_right = 0.5
	_label.anchor_top = 1.0
	_label.anchor_bottom = 1.0
	_label.offset_left = -160.0
	_label.offset_right = 160.0
	_label.offset_top = -BOTTOM + RADIUS + 6.0
	_label.offset_bottom = -BOTTOM + RADIUS + 28.0
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 13)
	_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	add_child(_label)
	visible = false


func set_progress(p: float) -> void:
	progress = clampf(p, 0.0, 1.0)
	visible = progress > 0.0
	if visible:
		_label.add_theme_color_override("font_color", color)
		_label.text = "[ HOLD %s: TURN BACK, BANK THE FOOTAGE ]" % key_name
	queue_redraw()


func _draw() -> void:
	if progress <= 0.0:
		return
	var c := Vector2(size.x * 0.5, size.y - BOTTOM)
	draw_arc(c, RADIUS, 0.0, TAU, 32, Color(color, 0.25), WIDTH, true)
	draw_arc(c, RADIUS, -PI * 0.5, -PI * 0.5 + TAU * progress, 32, color, WIDTH, true)
