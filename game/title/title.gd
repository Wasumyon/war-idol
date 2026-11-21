extends "res://ui/menu_frame.gd"
## The title screen. Main shows it at launch (unless --skip-title) and when the in-game
## menu's Main Menu is chosen. Items from docs/chaac_run_spec.md §11, plus Load (the restore
## points). It never starts the game itself: Main does, on its signals.

signal continue_requested
signal new_game_requested
signal load_requested(index: int)   ## a restore point was chosen and confirmed
signal load_manual_requested(number: int)   ## a manual save was chosen and confirmed

const SETTINGS_PANEL := preload("res://ui/settings_panel.gd")
const CONFIRM := preload("res://ui/confirm.gd")
const LOAD_PAGE := preload("res://ui/load_page.gd")

var has_save := false


## Called by Main before the title enters the tree.
func setup(save_exists: bool) -> void:
	has_save = save_exists


func _ready() -> void:
	name = "Title"
	if has_save:
		add_item("Continue", func() -> void: continue_requested.emit())
	add_item("New Game", _new_game)
	add_item("Load", _open_load)
	add_item("Settings", func() -> void: show_page(SETTINGS_PANEL.new()))
	add_item("Quit", func() -> void: get_tree().quit())
	set_home(_art())
	returned.connect(show_home)
	_sync_return()
	var first: Button = column.get_child(0)
	first.grab_focus.call_deferred()


func show_page(node: Control) -> void:
	super(node)
	_sync_return()


## Return shows only on a page, as in Ren'Py's main menu.
func _sync_return() -> void:
	if is_instance_valid(return_button):
		return_button.visible = not at_home()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not at_home():
		get_viewport().set_input_as_handled()
		show_home()


func _open_load() -> void:
	var page: Node = LOAD_PAGE.make(self)
	page.confirmed.connect(func(index: int) -> void: load_requested.emit(index))
	page.confirmed_manual.connect(func(number: int) -> void: load_manual_requested.emit(number))
	show_page(page)


func _new_game() -> void:
	if has_save:
		var box := CONFIRM.ask(self, "Start a new game?\nThis replaces your saved game.", "Start new game", "Cancel")
		if not await box.answered:
			return
	new_game_requested.emit()


## Placeholder for the title art.
func _art() -> Control:
	var art := Control.new()
	art.name = "Art"
	var title := Label.new()
	title.text = "WAR IDOL"
	title.add_theme_font_size_override("font_size", 64)
	title.position = Vector2(40, 150)
	art.add_child(title)
	var sub := Label.new()
	sub.text = "(title art placeholder)"
	sub.add_theme_color_override("font_color", DIM)
	sub.position = Vector2(46, 240)
	art.add_child(sub)
	return art
