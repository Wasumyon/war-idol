extends Node
## Run with --headless --path game res://tests/menus_test.tscn.
##
## Ticket 008: audio buses, the settings file, the title, the in-game menu, history,
## skipping read lines and restore points.

const VN_SCENE := preload("res://story/vn.tscn")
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
	_check(vn.music_player.bus == &"Music" and vn.sfx_player.bus == &"SFX", "the VN's music plays on Music, its effects on SFX")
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
	var before: float = vn._char_timer + vn._narr_pos
	vn._process(0.1)
	var fast: float = vn._char_timer + vn._narr_pos - before
	SETTINGS.text_speed = 1.0
	before = vn._char_timer + vn._narr_pos
	vn._process(0.1)
	var slow: float = vn._char_timer + vn._narr_pos - before
	_check(fast > slow * 1.5, "text speed scales the typewriter")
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
	_check(title.buttons["Load"].disabled, "Load is greyed out until the restore points")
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


func _check(condition: bool, message: String) -> bool:
	if not condition:
		_failures += 1
		push_error(message)
		print("FAIL  ", message)
	return condition
