extends VBoxContainer
## The Load page: the manual saves (by slot), then the autosaves (restore points, newest first), shown by the title and the in-game menu.
## Ticket 008 step 7. Each entry shows the place, "Day N", the time slot, the days to the
## next debt wall and the debt left (a field the restore point has no data for is left off),
## with the real-world date and time small in the corner. Choosing one asks first; on yes
## the page emits `confirmed(index)` and its owner has Main load it.

signal confirmed(index: int)          ## the restore point's file number (GameState.restore_points())
signal confirmed_manual(number: int)  ## the manual slot's number (GameState.manual_saves())

const CONFIRM := preload("res://ui/confirm.gd")
const MENU_FRAME := preload("res://ui/menu_frame.gd")
const DATA := preload("res://calendar/calendar_data.gd")
const EMPTY_TEXT := "No restore points yet.\nOne is made at the start of every fifth day and before the big moments."

const NO_SAVES_TEXT := "No saves yet.
Use Save in the in-game menu."

var saves: Array[Button] = []     ## the manual saves, by slot
var entries: Array[Button] = []   ## the autosaves (restore points), newest first
var _host: Node                   ## where the confirm box goes (a full-screen node)


static func make(host: Node) -> Node:
	var page: Node = load("res://ui/load_page.gd").new()
	page._host = host
	return page


func _ready() -> void:
	name = "Load"
	add_theme_constant_override("separation", 14)
	add_child(MENU_FRAME.heading("Load"))
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.name = "Sections"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	# Saves: the manual slots that hold something, by slot number.
	list.add_child(_section_label("Saves"))
	for save in GameState.manual_saves():
		if save.is_empty():
			continue
		var entry := entry_button(save, "Slot %d" % int(save.index))
		entry.name = "Save%d" % int(save.index)
		entry.pressed.connect(_ask.bind(save, true))
		list.add_child(entry)
		saves.append(entry)
	if saves.is_empty():
		list.add_child(_note("NoSaves", NO_SAVES_TEXT))
	# Autosaves: the restore points, newest first.
	list.add_child(_section_label("Autosaves"))
	var points := GameState.restore_points()
	if points.is_empty():
		list.add_child(_note("Empty", EMPTY_TEXT))
	for point in points:
		var entry := entry_button(point)
		entry.name = "Point%d" % int(point.index)
		entry.pressed.connect(_ask.bind(point, false))
		list.add_child(entry)
		entries.append(entry)
	var first: Button = saves[0] if not saves.is_empty() else (entries[0] if not entries.is_empty() else null)
	if first != null:
		first.grab_focus.call_deferred()


func _section_label(text: String) -> Label:
	var label := Label.new()
	label.name = text + "Heading"
	label.text = text
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	return label


func _note(node_name: String, text: String) -> Label:
	var note := Label.new()
	note.name = node_name
	note.text = text
	note.add_theme_color_override("font_color", MENU_FRAME.DIM)
	return note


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


## A save entry's button (no handler): its lines, and the real date and time small in the
## corner. `tag` (e.g. "Slot 2") is the first line when given. Shared with the Save page.
static func entry_button(point: Dictionary, tag := "") -> Button:
	var button := Button.new()
	button.name = "Point%d" % int(point.get("index", 0))
	button.custom_minimum_size = Vector2(600, 82)
	var lines := lines_for(point)
	if tag != "":
		lines.insert(0, tag)
	var text := Label.new()
	text.name = "Lines"
	text.text = "
".join(lines)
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


func _ask(point: Dictionary, manual: bool) -> void:
	var host := _host if is_instance_valid(_host) else self
	var box := CONFIRM.ask(host, "Go back to Day %d?\nYour current progress will be lost." % int(point.day),
		"Load", "Cancel")
	if await box.answered:
		if manual:
			confirmed_manual.emit(int(point.index))
		else:
			confirmed.emit(int(point.index))
