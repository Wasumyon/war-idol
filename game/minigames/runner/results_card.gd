class_name ResultsCard extends Control
## After the finale: what the run earned, in plain words. Enter or a click continues
## (runner_segment.gd reads the input; `ready_for_input()` holds it off for a moment so the
## click or key the player was already holding does not skip the card).

const SIZE := Vector2(360.0, 230.0)
const INPUT_DELAY := 0.5 # real seconds before Enter or a click counts

const TITLES := {
	"bailed": "The rig is burning. The MC turned back.",
	"complete": "Route complete. Heading home.",
	"early": "Turned back early. Footage banked.",
}

var color := Color(0.45, 1.0, 0.55)
var text := "" # the card's body, for tests
var _shown_us := 0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false


## info: {outcome, followers, money, grazes, best_snap ({} or {type, followers}), debug}
func show_result(info: Dictionary) -> void:
	var lines: Array[String] = [
		str(TITLES.get(str(info.get("outcome", "")), "Run over.")),
		"",
		"Followers this run: %d" % int(info.get("followers", 0)),
		"Money this run: $%d" % int(info.get("money", 0)),
		"Grazes: %d" % int(info.get("grazes", 0)),
	]
	var best: Dictionary = info.get("best_snap", {})
	if not best.is_empty():
		lines.append("Best snap: %s, %d followers" % [str(best.get("type", "?")), int(best.get("followers", 0))])
	lines.append("")
	lines.append("Enter or click to continue")
	if bool(info.get("debug", false)):
		lines.append("(debug build: R restarts)")
	text = "\n".join(lines)
	_build()
	_shown_us = Time.get_ticks_usec()
	visible = true


func ready_for_input() -> bool:
	return visible and Time.get_ticks_usec() - _shown_us >= int(INPUT_DELAY * 1.0e6)


func _build() -> void:
	for child in get_children():
		child.queue_free()
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.04, 0.02, 0.82)
	style.border_color = color
	style.set_border_width_all(2)
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -SIZE.x * 0.5
	panel.offset_right = SIZE.x * 0.5
	panel.offset_top = -SIZE.y * 0.5
	panel.offset_bottom = SIZE.y * 0.5
	add_child(panel)
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.offset_left = 16
	label.offset_top = 14
	label.offset_right = -16
	label.offset_bottom = -14
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", color)
	label.text = text
	panel.add_child(label)
