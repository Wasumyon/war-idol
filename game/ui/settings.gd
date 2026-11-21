extends RefCounted
## The player's settings: volumes, fullscreen, text speed, how many restore points to keep. Kept apart from the campaign in
## user://settings.cfg (a ConfigFile), so a new game or a restore never touches them.
## GameState loads and applies them at launch; the settings panel changes and saves them.
## Spec: docs/chaac_run_spec.md §11, ticket 008 step 2.

## Volume key -> audio bus (game/default_bus_layout.tres).
const BUSES := {"master": &"Master", "music": &"Music", "sfx": &"SFX"}
const TEXT_SPEED_MIN := 0.5
const TEXT_SPEED_MAX := 3.0
const RESTORE_POINTS_MIN := 1
const RESTORE_POINTS_MAX := 6

static var path := "user://settings.cfg"
## 0..1, linear (a slider's position), per key of BUSES.
static var volume := {"master": 1.0, "music": 1.0, "sfx": 1.0}
static var fullscreen := false
## Multiplies the VN typewriter: 1 is the written speed, 2 twice as fast.
static var text_speed := 1.0
## How many restore points are kept (ticket 008 step 7). Wesley: 3 by default, 1 to 6.
static var restore_points := 3


static func load_and_apply() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path) == OK:
		for key in BUSES:
			volume[key] = clampf(float(cfg.get_value("audio", key, volume[key])), 0.0, 1.0)
		fullscreen = bool(cfg.get_value("display", "fullscreen", fullscreen))
		text_speed = clampf(float(cfg.get_value("text", "speed", text_speed)), TEXT_SPEED_MIN, TEXT_SPEED_MAX)
		restore_points = clampi(int(cfg.get_value("saves", "restore_points", restore_points)), RESTORE_POINTS_MIN, RESTORE_POINTS_MAX)
	for key in BUSES:
		_apply_volume(key)
	_apply_fullscreen()


static func save() -> Error:
	var cfg := ConfigFile.new()
	for key in BUSES:
		cfg.set_value("audio", key, volume[key])
	cfg.set_value("display", "fullscreen", fullscreen)
	cfg.set_value("text", "speed", text_speed)
	cfg.set_value("saves", "restore_points", restore_points)
	return cfg.save(path)


static func set_volume(key: String, value: float) -> void:
	volume[key] = clampf(value, 0.0, 1.0)
	_apply_volume(key)
	save()


static func set_fullscreen(on: bool) -> void:
	fullscreen = on
	_apply_fullscreen()
	save()


static func set_text_speed(value: float) -> void:
	text_speed = clampf(value, TEXT_SPEED_MIN, TEXT_SPEED_MAX)
	save()


## Lowering it deletes the oldest restore points over the new count at once.
static func set_restore_points(count: int) -> void:
	restore_points = clampi(count, RESTORE_POINTS_MIN, RESTORE_POINTS_MAX)
	save()
	GameState.trim_restore_points()


static func _apply_volume(key: String) -> void:
	var bus := AudioServer.get_bus_index(BUSES[key])
	if bus < 0:
		return
	var v: float = volume[key]
	AudioServer.set_bus_mute(bus, v <= 0.0)
	if v > 0.0:
		AudioServer.set_bus_volume_db(bus, linear_to_db(v))


static func _apply_fullscreen() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.window_get_mode()
	var is_full := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if fullscreen and not is_full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif not fullscreen and is_full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
