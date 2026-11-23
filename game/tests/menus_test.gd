extends Node
## Run with --headless --path game res://tests/menus_test.tscn.
##
## Ticket 008: audio buses, the settings file, the title, the in-game menu, history,
## skipping read lines and restore points.

const VN_SCENE := preload("res://story/vn_segment.tscn")
const PLAYER := preload("res://vn_engine/vn.gd")
const SETTINGS := preload("res://ui/settings.gd")
const SETTINGS_PANEL := preload("res://ui/settings_panel.gd")
const MAIN := preload("res://main/main.tscn")

var _failures := 0
var _main: Node
var _fresh: Dictionary
var _save_path := ""


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	await _check_buses()
	_check_settings()
	_use_temp_save()
	await _check_title()
	await _check_menu()
	await _check_history()
	await _check_skip()
	await _finish()


func _finish() -> void:
	await get_tree().process_frame
	if is_instance_valid(_main):
		_main.free()
	get_tree().paused = false
	DirAccess.remove_absolute(_save_path)
	print("Menus test: %d failure(s)" % _failures)
	get_tree().quit(int(_failures > 0))


func _check_buses() -> void:
	_check(AudioServer.get_bus_index(&"Music") > 0 and AudioServer.get_bus_index(&"SFX") > 0,
		"the Music and SFX buses exist")
	_check(AudioServer.get_bus_send(AudioServer.get_bus_index(&"Music")) == &"Master"
		and AudioServer.get_bus_send(AudioServer.get_bus_index(&"SFX")) == &"Master",
		"Music and SFX feed Master")
	var player := AudioStreamPlayer2D.new()
	add_child(player)
	_check(player.bus == &"SFX", "a sound with no bus of its own plays on SFX")
	player.free()
	var vn: Node = VN_SCENE.instantiate()
	vn.begin({"file": "res://story/scenes/placeholder/offer_canteen.txt"})
	add_child(vn)
	_check(vn.player.music_player.bus == &"Music" and vn.player.sfx_player.bus == &"SFX", "the VN's music plays on Music, its effects on SFX")
	vn.free()


func _check_settings() -> void:
	var real_path := SETTINGS.path
	SETTINGS.path = OS.get_temp_dir().path_join("war-idol-settings-test-%d.cfg" % OS.get_process_id())
	var panel: Node = SETTINGS_PANEL.new()
	add_child(panel)
	panel.sliders["music"].value = 0.5
	panel.sliders["sfx"].value = 0.0
	panel.sliders["text_speed"].value = 2.0
	var music := AudioServer.get_bus_index(&"Music")
	var sfx := AudioServer.get_bus_index(&"SFX")
	_check(is_equal_approx(AudioServer.get_bus_volume_db(music), linear_to_db(0.5)), "the music slider sets the Music bus")
	_check(AudioServer.is_bus_mute(sfx) and not AudioServer.is_bus_mute(music), "the effects slider at zero mutes SFX only")
	_check(FileAccess.file_exists(SETTINGS.path), "a change writes the settings file")
	# A relaunch: forget the values, read them back.
	SETTINGS.volume = {"master": 1.0, "music": 1.0, "sfx": 1.0}
	SETTINGS.text_speed = 1.0
	SETTINGS.load_and_apply()
	_check(is_equal_approx(SETTINGS.volume.music, 0.5) and SETTINGS.volume.sfx == 0.0 and SETTINGS.text_speed == 2.0,
		"settings survive a relaunch")
	_check(AudioServer.is_bus_mute(sfx), "loaded settings are applied to the buses")
	var vn: Node = VN_SCENE.instantiate()
	vn.begin({"file": "res://story/scenes/placeholder/offer_canteen.txt"})
	add_child(vn)
	var game: Node = get_node("/root/Game")
	SETTINGS.text_speed = 2.0
	vn._process(0.0)
	_check(is_equal_approx(game.text_speed, 2.0), "the text-speed slider reaches the engine's typewriter")
	SETTINGS.text_speed = 1.0
	vn._process(0.0)
	_check(is_equal_approx(game.text_speed, 1.0), "... and back")
	vn.free()
	panel.free()
	DirAccess.remove_absolute(SETTINGS.path)
	SETTINGS.path = real_path
	SETTINGS.volume = {"master": 1.0, "music": 1.0, "sfx": 1.0}
	SETTINGS.load_and_apply()


func _use_temp_save() -> void:
	var defaults: Node = GameState.get_script().new()
	_fresh = defaults._snapshot()
	defaults.free()
	_save_path = OS.get_temp_dir().path_join("war-idol-menus-test-%d.save" % OS.get_process_id())
	DirAccess.remove_absolute(_save_path)
	GameState._save_path = _save_path
	GameState.debug_first_shot = false
	GameState.reload_campaign()


## A relaunch (without --skip-title): a new Main over whatever the save holds.
func _boot(skip_title := false) -> Node:
	await get_tree().process_frame
	if is_instance_valid(_main):
		_main.free()
	GameState.reload_campaign()
	_main = MAIN.instantiate()
	_main.skip_title = skip_title
	get_tree().root.add_child(_main)
	return await _main.shown


func _check_title() -> void:
	var title: Node = await _boot()
	_check(title.name == &"Title" and _main.at_title, "a launch shows the title")
	_check(not title.buttons.has("Continue"), "no save: no Continue")
	_check(not title.buttons["Load"].disabled, "Load is open (restore points: restore_points_test)")
	_check(not _main._phone_button.visible, "the title shows no phone")
	title.buttons["Settings"].pressed.emit()
	_check(title.page.name == &"Settings" and title.return_button.visible, "Settings opens on the right, with Return")
	title.return_button.pressed.emit()
	_check(title.at_home() and not title.return_button.visible, "Return goes back to the title art")
	title.buttons["New Game"].pressed.emit()
	var opener: Node = await _main.shown
	_check(opener.name == &"Opener" and not _main.at_title, "New Game with no save starts at the cold open")
	_check(FileAccess.file_exists(_save_path), "New Game writes the save")

	# A save that has moved on: Day 2.
	_check(GameState.jump_to_day(2) == OK, "move the save to Day 2")
	title = await _boot()
	_check(title.buttons.has("Continue"), "a save: Continue shows")
	title.buttons["Continue"].pressed.emit()
	var hub: Node = await _main.shown
	_check(hub.name == &"Hub" and GameState.day == 2, "Continue resumes the save")

	title = await _boot()
	title.buttons["New Game"].pressed.emit()
	var box: Node = title.get_node_or_null("Confirm")
	if _check(box != null, "New Game over a save asks first"):
		box.no_button.pressed.emit()
		await get_tree().process_frame
		_check(GameState.day == 2 and _main.current == title, "saying no keeps the save")
		title.buttons["New Game"].pressed.emit()
		title.get_node("Confirm").yes_button.pressed.emit()
		opener = await _main.shown
		_check(opener.name == &"Opener" and GameState.day == 1 and GameState.segment_done("d01_opener") == false,
			"saying yes starts fresh")
	var skipped: Node = await _boot(true)
	_check(skipped.name == &"Opener", "--skip-title goes straight to the calendar")


func _esc() -> void:
	var event := InputEventAction.new()
	event.action = &"ui_cancel"
	event.pressed = true
	get_tree().root.push_input(event)
	await get_tree().process_frame


func _check_menu() -> void:
	# The opener from the last title check is on screen: a segment in play.
	var pause: Node = _main.pause
	await _esc()
	_check(pause.visible and get_tree().paused, "Esc in a segment opens the menu and pauses")
	for item in ["History", "Settings", "Files", "Main Menu", "Quit"]:
		_check(pause.frame.buttons.has(item), "the menu has " + item)
	pause.frame.buttons["Settings"].pressed.emit()
	_check(pause.frame.page.name == &"Settings", "Settings opens in the menu")
	await _esc()
	_check(not pause.visible and not get_tree().paused, "Esc closes the menu and unpauses")
	pause.open()
	pause.frame.return_button.pressed.emit()
	_check(not pause.visible and not get_tree().paused, "Return closes the menu")

	pause.open()
	pause.frame.buttons["Main Menu"].pressed.emit()
	var box: Node = pause.get_node_or_null("Confirm")
	if not _check(box != null, "Main Menu asks first"):
		return
	_check(box.question.contains("start again"), "it warns that the scene in play restarts")
	await _esc()
	_check(pause.visible and not is_instance_valid(box), "Esc answers no and keeps the menu open")
	await get_tree().process_frame
	# Half-played effects must not survive: they are thrown away on the way to the title.
	GameState.add_stat("hype", 50)
	pause.frame.buttons["Main Menu"].pressed.emit()
	pause.get_node("Confirm").yes_button.pressed.emit()
	var title: Node = await _main.shown
	_check(title.name == &"Title" and not get_tree().paused, "yes returns to the title, unpaused")
	_check(GameState.get_stat("hype") == 0, "what the scene changed in memory is thrown away")
	await _esc()
	_check(not pause.visible, "Esc does nothing on the title")
	title.buttons["Continue"].pressed.emit()
	var again: Node = await _main.shown
	_check(again.name == &"Opener", "Continue replays the segment from its start")

	var hub: Node
	GameState.jump_to_day(2)
	hub = await _boot(true)
	pause = _main.pause
	await _esc()
	_check(pause.visible and get_tree().paused, "Esc in the hub opens the menu")
	pause.frame.buttons["Quit"].pressed.emit()
	_check(not pause.get_node("Confirm").question.contains("start again"), "in the hub, Quit has no restart warning")
	pause.get_node("Confirm").no_button.pressed.emit()
	pause.close()
	hub.get_node("Menu").pressed.emit()
	_check(pause.visible, "the hub's Menu opens it too")
	pause.close()


func _check_history() -> void:
	var history := preload("res://ui/history.gd")
	history.clear()
	GameState.jump_to_day(2)
	var hub: Node = await _boot(true)
	hub.get_node("Missions").pressed.emit()
	hub.get_node("Panel/Column/Body/offer_canteen").pressed.emit()
	var vn: Node = await _main.shown
	vn.player.advance()
	vn.player.advance()
	var texts := []
	for line in history.lines:
		texts.append(str(line.who) + "|" + str(line.text))
	_check(texts.size() == 2 and texts[0].contains("Two trays") and texts[1].begins_with("Chip|Placeholder scene"),
		"the scene's lines are recorded with their speakers: %s" % str(texts))
	# Mouse wheel up goes back a line (Ren'Py's way), it no longer opens History.
	var line_before: String = vn.player.line_id()
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	get_tree().root.push_input(wheel)
	await get_tree().process_frame
	var pause: Node = _main.pause
	_check(not pause.visible and vn.player.line_id() != line_before, "the mouse wheel up goes back a line, not to History")
	vn.get_node("QuickMenu/History").pressed.emit()
	_check(pause.visible and pause.frame.page.name == &"History", "the quick menu's History opens it")
	var list: Node = pause.frame.page.get_node("Scroll/Lines")
	_check(list.get_child_count() >= 2, "History lists the lines")
	pause.close()


func _play(file: String) -> Node:
	var vn: Node = VN_SCENE.instantiate()
	vn.begin({"file": file})
	add_child(vn)
	return vn


## Runs frames until skipping settles.
func _run_skip(vn: Node) -> void:
	for i in 400:
		await get_tree().process_frame
		if vn.player.skip_mode == PLAYER.SKIP_OFF:
			return


func _check_skip() -> void:
	const FILE := "res://tests/skip_scene.txt"
	var vn := _play(FILE)
	await get_tree().process_frame
	vn.set_skip(true)
	await _run_skip(vn)
	var p: Control = vn.player
	_check(p.skip_mode == PLAYER.SKIP_OFF and p.narration_label.text.contains("First line"), "Skip stops at once on an unread line")
	for i in 20:
		if p.choices.get_child_count() > 0:
			break
		p.advance()
		await get_tree().process_frame
	p.choices.get_child(0).pressed.emit()
	await get_tree().process_frame
	_check(p.text_label.text == "After left.", "first time through: chose Left")
	vn.free()
	GameState.flush_read_lines()
	GameState._read = {}
	GameState._load_read_lines()

	vn = _play(FILE)
	p = vn.player
	await get_tree().process_frame
	vn.set_skip(true)
	await _run_skip(vn)
	_check(p.skip_mode == PLAYER.SKIP_OFF and p.choices.get_child_count() == 2 and p.text_label.text == "Pick one.",
		"Skip passes read lines (kept in the file) and stops at the choice")
	p.choices.get_child(1).pressed.emit()
	await get_tree().process_frame
	vn.set_skip(true)
	await _run_skip(vn)
	_check(p.skip_mode == PLAYER.SKIP_OFF and p.text_label.text == "After right.", "Skip stops at the first unread line")
	vn.free()


func _check(condition: bool, message: String) -> bool:
	if not condition:
		_failures += 1
		push_error(message)
		print("FAIL  ", message)
	return condition
