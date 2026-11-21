extends Node
## Run with --headless --path game res://tests/menus_test.tscn.
##
## Ticket 008: audio buses, the settings file, the title, the in-game menu, history,
## skipping read lines and restore points.

const VN_SCENE := preload("res://story/vn.tscn")
const SETTINGS := preload("res://ui/settings.gd")
const SETTINGS_PANEL := preload("res://ui/settings_panel.gd")

var _failures := 0


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	await _check_buses()
	_check_settings()
	_finish()


func _finish() -> void:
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


func _check(condition: bool, message: String) -> bool:
	if not condition:
		_failures += 1
		push_error(message)
		print("FAIL  ", message)
	return condition
