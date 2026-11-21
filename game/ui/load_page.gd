extends VBoxContainer
## The Load page: the restore points, newest first, shown by the title and the in-game menu.
## Ticket 008 step 7. Each entry shows the place, "Day N", the time slot, the days to the
## next debt wall and the debt left (a field the restore point has no data for is left off),
## with the real-world date and time small in the corner. Choosing one asks first; on yes
## the page emits `confirmed(index)` and its owner has Main load it.

signal confirmed(index: int)   ## the restore point's file number (GameState.restore_points())

const CONFIRM := preload("res://ui/confirm.gd")
const MENU_FRAME := preload("res://ui/menu_frame.gd")
const DATA := preload("res://calendar/calendar_data.gd")
const EMPTY_TEXT := "No restore points yet.\nOne is made at the start of every fifth day and before the big moments."

var entries: Array[Button] = []   ## newest first
var _host: Node                   ## where the confirm box goes (a full-screen node)


static func make(host: Node) -> Node:
	var page: Node = load("res://ui/load_page.gd").new()
	page._host = host
	return page


func _ready() -> void:
	name = "Load"
	add_theme_constant_override("separation", 14)
	add_child(MENU_FRAME.heading("Load"))
	var points := GameState.restore_points()
	if points.is_empty():
		var empty := Label.new()
		empty.name = "Empty"
		empty.text = EMPTY_TEXT
		empty.add_theme_color_override("font_color", MENU_FRAME.DIM)
		add_child(empty)
		return
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.name = "Points"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	for point in points:
		var entry := _entry(point)
		list.add_child(entry)
		entries.append(entry)
	entries[0].grab_focus.call_deferred()


## The lines an entry shows, top to bottom, fields with no data left off.
static func lines_for(point: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	if str(point.get("location", "")) != "":
		out.append(str(point.location))
	var when := "Day %d" % int(point.get("day", 1))
	var slot := int(point.get("slot", -1))
	if slot >= 0 and slot < DATA.SLOT_NAMES.size():
		when += ", " + str(DATA.SLOT_NAMES[slot]).to_lower()
	out.append(when)
	var money := PackedStringArray()
	if point.has("wall_in"):
		var n := int(point.wall_in)
		money.append("Debt wall today" if n == 0 else "Debt wall in %d day%s" % [n, "" if n == 1 else "s"])
	if point.has("debt"):
		money.append("Debt left $%d" % int(point.debt))
	if not money.is_empty():
		out.append(" · ".join(money))
	return out


func _entry(point: Dictionary) -> Button:
	var button := Button.new()
	button.name = "Point%d" % int(point.index)
	button.custom_minimum_size = Vector2(600, 82)
	button.pressed.connect(_ask.bind(point))
	var lines := lines_for(point)
	var text := Label.new()
	text.name = "Lines"
	text.text = "\n".join(lines)
	text.position = Vector2(14, 8)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(text)
	button.custom_minimum_size.y = maxf(82.0, 16.0 + 26.0 * lines.size())
	var stamp := Label.new()
	stamp.name = "SavedAt"
	stamp.text = str(point.get("saved_at", "")).replace("T", " ").left(16)
	stamp.add_theme_font_size_override("font_size", 12)
	stamp.add_theme_color_override("font_color", MENU_FRAME.DIM)
	stamp.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	stamp.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	stamp.offset_right = -10
	stamp.offset_top = 6
	stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(stamp)
	return button


func _ask(point: Dictionary) -> void:
	var host := _host if is_instance_valid(_host) else self
	var box := CONFIRM.ask(host, "Go back to Day %d?\nEverything after this point will be lost." % int(point.day),
		"Load", "Cancel")
	if await box.answered:
		confirmed.emit(int(point.index))
