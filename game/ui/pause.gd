extends CanvasLayer
## The in-game menu. Esc opens and closes it; the tree stays paused while it is open.
## Ren'Py's game-menu layout (ui/menu_frame.gd): History, Save, Load, Settings, Files, Main Menu and Quit
## on the left, Return at the bottom. This layer keeps processing while everything else stops.
## It sits first under Main so it sees Esc last: an open phone or file closes first.

const MENU_FRAME := preload("res://ui/menu_frame.gd")
const SETTINGS_PANEL := preload("res://ui/settings_panel.gd")
const HISTORY := preload("res://ui/history.gd")
const CONFIRM := preload("res://ui/confirm.gd")
const LOAD_PAGE := preload("res://ui/load_page.gd")
const SAVE_PAGE := preload("res://ui/save_page.gd")
const CALENDAR := preload("res://calendar/calendar.gd")

var frame: Control
var _status: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	frame = MENU_FRAME.new()
	frame.name = "Menu"
	add_child(frame)
	frame.add_item("History", open_history)
	frame.add_item("Save", _open_save)
	frame.add_item("Load", _open_load)
	frame.add_item("Settings", func() -> void: frame.show_page(SETTINGS_PANEL.new()))
	frame.add_item("Files", func() -> void: _main().dossier.open())
	frame.add_item("Main Menu", _to_title)
	frame.add_item("Quit", _quit)
	frame.set_home(_home())
	frame.returned.connect(close)


func _main() -> Node:
	return get_parent()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if visible:
			close()
		else:
			open()


func open() -> void:
	var main := _main()
	if visible or main.transition.is_busy() or main.at_title:
		return
	_status.text = "Day %d, %s" % [GameState.day, CALENDAR.slot_name().to_lower()]
	frame.show_home()
	show()
	get_tree().paused = true
	frame.buttons["History"].grab_focus()


## Opens the menu on the History page (also the mouse wheel in a scene).
func open_history() -> void:
	open()
	if visible:
		frame.show_page(HISTORY.page())


func close() -> void:
	hide()
	get_tree().paused = false


func _home() -> Control:
	var home := VBoxContainer.new()
	home.name = "Paused"
	home.add_child(MENU_FRAME.heading("Paused"))
	_status = Label.new()
	_status.name = "Status"
	home.add_child(_status)
	return home


## Saves are made only between segments, so leaving now replays the one in play.
func _warning() -> String:
	if _main().current_id == "":
		return ""
	return "\nThe current scene or run will start again from its beginning."


## The manual slots. Choosing one (after an overwrite confirm) has Main write it; the page
## is then rebuilt to show it. Nothing happens while the transition is busy.
func _open_save() -> void:
	var main := _main()
	var page: Node = SAVE_PAGE.make(self, main.current_id != "" and not main.can_capture_vn_line())
	page.chosen.connect(func(number: int) -> void:
		if main.transition.is_busy():
			return
		if main.save_manual(number) == OK:
			_open_save())
	frame.show_page(page)


## The manual saves and the autosaves. The page asks before loading; then the menu closes
## and Main loads.
func _open_load() -> void:
	var page: Node = LOAD_PAGE.make(self)
	page.confirmed.connect(func(index: int) -> void:
		close()
		_main().load_restore_point(index))
	page.confirmed_manual.connect(func(number: int) -> void:
		close()
		_main().load_manual(number))
	frame.show_page(page)


func _to_title() -> void:
	var box := CONFIRM.ask(self, "Return to the title screen?" + _warning(), "Main Menu", "Cancel")
	if await box.answered:
		close()
		_main().return_to_title()


func _quit() -> void:
	var box := CONFIRM.ask(self, "Quit the game?" + _warning(), "Quit", "Cancel")
	if await box.answered:
		get_tree().quit()
