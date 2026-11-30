extends VBoxContainer
## The Save page of the in-game menu (not on the title). Ticket 013 step 2: six manual slots,
## each shown like a restore point; an empty one says "Empty slot". Choosing a slot asks
## first ("Overwrite this save?") if it holds something, then emits `chosen(number)` and the
## menu has Main write it. When saving cannot capture the exact line (e.g. a minigame run),
## `segment_in_play` shows a note that the save holds the start of that scene or run.

signal chosen(number: int)   ## the slot to write (1 to GameState.MANUAL_SLOTS)

const CONFIRM := preload("res://ui/confirm.gd")
const MENU_FRAME := preload("res://ui/menu_frame.gd")
const LOAD_PAGE := preload("res://ui/load_page.gd")
const EMPTY_SLOT := "Empty slot"
const SEGMENT_NOTE := "Saves at the start of this scene or run."

var slots: Array[Button] = []   ## one per slot, in order
var segment_in_play := false
var _host: Node                 ## where the confirm box goes (a full-screen node)


static func make(host: Node, in_play: bool) -> Node:
	var page: Node = load("res://ui/save_page.gd").new()
	page._host = host
	page.segment_in_play = in_play
	return page


func _ready() -> void:
	name = "Save"
	add_theme_constant_override("separation", 10)
	add_child(MENU_FRAME.heading("Save"))
	if segment_in_play:
		var note := Label.new()
		note.name = "Note"
		note.text = SEGMENT_NOTE
		note.add_theme_color_override("font_color", MENU_FRAME.DIM)
		add_child(note)
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.name = "Slots"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	var saves := GameState.manual_saves()
	for i in saves.size():
		var save: Dictionary = saves[i]
		var button: Button
		if save.is_empty():
			button = Button.new()
			button.custom_minimum_size = Vector2(600, 56)
			var label := Label.new()
			label.name = "Lines"
			label.text = "Slot %d\n%s" % [i + 1, EMPTY_SLOT]
			label.position = Vector2(14, 4)
			label.add_theme_color_override("font_color", MENU_FRAME.DIM)
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(label)
		else:
			button = LOAD_PAGE.entry_button(save, "Slot %d" % (i + 1))
		button.name = "Slot%d" % (i + 1)
		button.pressed.connect(_choose.bind(i + 1, not save.is_empty()))
		list.add_child(button)
		slots.append(button)
	slots[0].grab_focus.call_deferred()


func _choose(number: int, occupied: bool) -> void:
	if occupied:
		var host := _host if is_instance_valid(_host) else self
		var box := CONFIRM.ask(host, "Overwrite this save?", "Overwrite", "Cancel")
		if not await box.answered:
			return
	chosen.emit(number)
