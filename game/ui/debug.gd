extends CanvasLayer
## Debug builds only. F3 shows it: the saved state, a day jump, a flag toggle, a segment skip.
##
## Hotkeys work anywhere in a debug build, panel open or not. Each is also a button in the
## panel's bottom row, labelled with its key, so the panel is the list of them.
## To add one: a _hotkey() line in _ready() and a debug_* function on Main.
## F1–F2 and F12 are left free (help, OS screenshot tools); F3 is the panel itself.
## Shift+F1/F2/F3 belong to the VN engine's debug tools in an engine scene, so a key with Shift
## held is ignored here.

var _state: Label
var _day: SpinBox
var _flag: LineEdit
var _hotkeys := {}   ## keycode -> Callable
var _runner_stage: OptionButton
var _runner_seed: SpinBox
var _runner_start: SpinBox
var _vn_scene: OptionButton
var _vn_shot: OptionButton


func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	hide()
	var panel := PanelContainer.new()
	panel.position = Vector2(8, 8)
	add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	_state = Label.new()
	_state.custom_minimum_size.x = 520
	_state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_state.add_theme_font_size_override("font_size", 12)
	column.add_child(_state)
	var row := HBoxContainer.new()
	column.add_child(row)
	_day = SpinBox.new()
	_day.min_value = 1
	_day.max_value = 99
	row.add_child(_day)
	_button(row, "Jump to day", func() -> void: get_parent().debug_jump(int(_day.value)))
	_flag = LineEdit.new()
	_flag.placeholder_text = "flag"
	_flag.custom_minimum_size.x = 140
	row.add_child(_flag)
	_button(row, "Toggle flag", func() -> void: get_parent().debug_toggle_flag(_flag.text.strip_edges()))
	_button(row, "Skip segment", func() -> void: get_parent().debug_skip())
	var keys := HBoxContainer.new()
	column.add_child(keys)
	_hotkey(keys, KEY_F4, "File all entries", func() -> void: get_parent().debug_file_all())
	_hotkey(keys, KEY_F5, "Toggle visor reveal", func() -> void: get_parent().debug_toggle_reveal())
	_hotkey(keys, KEY_F6, "Play tunnel (hub only)", func() -> void: get_parent().debug_tunnel())
	_hotkey(keys, KEY_F8, "Toggle runner bend", func() -> void: get_parent().debug_toggle_bend())
	var runner_row := HBoxContainer.new()
	column.add_child(runner_row)
	_runner_stage = OptionButton.new()
	runner_row.add_child(_runner_stage)
	var files := DirAccess.get_files_at("res://minigames/runner/routes/")
	files.sort()
	for file in files:
		file = file.trim_suffix(".remap")   # exported builds list converted resources as .remap
		if file.ends_with(".tres"):
			var def := load("res://minigames/runner/routes/" + file) as RouteDef
			if def == null:
				continue
			_runner_stage.add_item("%s (%s)" % [def.display_name, def.tier])
			_runner_stage.set_item_metadata(_runner_stage.item_count - 1, def.zone_id)
			if def.zone_id == "supply_road":
				_runner_stage.select(_runner_stage.item_count - 1)
	var seed_label := Label.new()
	seed_label.text = "Seed (0=random)"
	runner_row.add_child(seed_label)
	_runner_seed = SpinBox.new()
	_runner_seed.max_value = 2147483647
	_runner_seed.custom_minimum_size.x = 130
	runner_row.add_child(_runner_seed)
	var time_label := Label.new()
	time_label.text = "Start (0–1)"
	runner_row.add_child(time_label)
	_runner_start = SpinBox.new()
	_runner_start.max_value = 1.0
	_runner_start.step = 0.01
	runner_row.add_child(_runner_start)
	_hotkey(runner_row, KEY_F7, "Play runner (hub only)", func() -> void:
		if _runner_stage.selected < 0:
			return
		hide()
		get_parent().debug_runner(str(_runner_stage.get_selected_metadata()),
			int(_runner_seed.value), float(_runner_start.value)))
	# The shared VN engine, side by side with the old player (ticket 017).
	var vn_row := HBoxContainer.new()
	column.add_child(vn_row)
	_vn_scene = OptionButton.new()
	vn_row.add_child(_vn_scene)
	_vn_scene.add_item("Day 1 opening (00-04)")
	_vn_scene.set_item_metadata(0, Array(GameState.chapters))
	for dir in ["res://story/scenes/", "res://story/scenes/placeholder/"]:
		var scenes := DirAccess.get_files_at(dir)
		scenes.sort()
		for file in scenes:
			if file.ends_with(".txt") and not file.begins_with("_"):
				_vn_scene.add_item(file.get_basename())
				_vn_scene.set_item_metadata(_vn_scene.item_count - 1, [dir + file])
	var shot_label := Label.new()
	shot_label.text = "First shot"
	vn_row.add_child(shot_label)
	_vn_shot = OptionButton.new()
	_vn_shot.add_item("capture")
	_vn_shot.add_item("miss")
	vn_row.add_child(_vn_shot)
	_hotkey(vn_row, KEY_F9, "Play scene in engine VN (hub only)", func() -> void:
		hide()
		get_parent().debug_vn(_vn_scene.get_selected_metadata(), _vn_shot.get_item_text(_vn_shot.selected)))


func _hotkey(parent: Node, key: Key, text: String, action: Callable) -> void:
	assert(not _hotkeys.has(key) and key != KEY_F3, "debug hotkey taken: " + OS.get_keycode_string(key))
	_hotkeys[key] = action
	_button(parent, "%s  %s" % [OS.get_keycode_string(key), text], action)


func _button(parent: Node, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.pressed.connect(action)
	parent.add_child(button)


func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.shift_pressed:
		return   # Shift+F1/F2/F3 are the VN engine's own debug tools (story/vn_config.tres)
	if event.keycode == KEY_F3:
		visible = not visible
		_day.value = GameState.day
		get_viewport().set_input_as_handled()
	elif _hotkeys.has(event.keycode):
		_hotkeys[event.keycode].call()
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if visible:
		_state.text = "%s\nsegment: %s | done: %s" % [
			GameState.debug_line(), get_parent().current_id, str(GameState.done_segments.keys())]
