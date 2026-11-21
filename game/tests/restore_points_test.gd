extends Node
## Run with --headless --path game res://tests/restore_points_test.tscn.
##
## Ticket 008 step 7: restore points. Rotation, the count setting, the triggers, the Load
## page, the confirm, and loading one over the campaign. Uses scratch files only: a temp
## campaign save, a temp settings file, and GameState's test-run restore base.

const CALENDAR := preload("res://calendar/calendar.gd")
const SETTINGS := preload("res://ui/settings.gd")
const SETTINGS_PANEL := preload("res://ui/settings_panel.gd")
const LOAD_PAGE := preload("res://ui/load_page.gd")
const MAIN := preload("res://main/main.tscn")

var _failures := 0
var _main: Node
var _save_path := ""
var _real_settings_path := ""
var _real_count := 3


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	_setup()
	_check_calendar()
	_check_rotation()
	_check_count_setting()
	_check_lines()
	await _check_triggers()
	await _check_load_from_title()
	await _check_load_from_menu()
	await _check_empty()
	_check_broken_campaign()
	await _finish()


func _setup() -> void:
	_check(GameState._restore_base.contains("restore-test-"), "a test run keeps restore points in a scratch place")
	_save_path = OS.get_temp_dir().path_join("war-idol-restore-campaign-test-%d.save" % OS.get_process_id())
	DirAccess.remove_absolute(_save_path)
	GameState._save_path = _save_path
	GameState.debug_first_shot = false
	GameState.reload_campaign()
	_real_settings_path = SETTINGS.path
	_real_count = SETTINGS.restore_points
	SETTINGS.path = OS.get_temp_dir().path_join("war-idol-restore-settings-test-%d.cfg" % OS.get_process_id())
	SETTINGS.restore_points = 3
	GameState.clear_restore_points()
	GameState.new_campaign()


func _finish() -> void:
	await get_tree().process_frame
	if is_instance_valid(_main):
		_main.free()
	get_tree().paused = false
	GameState.clear_restore_points()
	DirAccess.remove_absolute(_save_path)
	DirAccess.remove_absolute(SETTINGS.path)
	SETTINGS.path = _real_settings_path
	SETTINGS.restore_points = _real_count
	print("Restore points test: %d failure(s)" % _failures)
	get_tree().quit(int(_failures > 0))


func _check_calendar() -> void:
	_check(CALENDAR.restore_mark({"restore": "big_choice"}) == "big_choice"
		and CALENDAR.restore_mark({"restore": "finale"}) == "finale"
		and CALENDAR.restore_mark({"restore": "debt_wall"}) == "debt_wall", "the three restore marks are read")
	_check(CALENDAR.restore_mark({}) == "" and CALENDAR.restore_mark({"restore": "nap"}) == "",
		"no mark, or an unknown one, makes no restore point")
	_check(CALENDAR.days_to_wall(3, [5, 10]) == 2 and CALENDAR.days_to_wall(5, [5, 10]) == 0
		and CALENDAR.days_to_wall(11, [5, 10]) == -1 and CALENDAR.days_to_wall(3, []) == -1,
		"days to the next debt wall")
	_check(CALENDAR.restore_info({"title": "Canteen", "place": "Keno's bar"}, 3, [5]) == {"location": "Keno's bar", "wall_in": 2},
		"a restore point records the place and the days to the wall")
	_check(CALENDAR.restore_info({"title": "Canteen"}, 3, []) == {"location": "Canteen"},
		"no place: the title stands in; no walls: no countdown")
	_check(CALENDAR.restore_info({}, 3, []).is_empty(), "the hub with no walls records nothing extra")


## Makes a restore point at `day`.
func _point_at(day: int) -> void:
	GameState.jump_to_day(day)
	GameState.make_restore_point("checkpoint")


func _days() -> Array:
	return GameState.restore_points().map(func(p: Dictionary) -> int: return int(p.day))


func _check_rotation() -> void:
	GameState.clear_restore_points()
	for day in [1, 2, 3, 4]:
		_point_at(day)
	_check(_days() == [4, 3, 2], "three are kept, newest first, the oldest replaced: %s" % str(_days()))
	var point: Dictionary = GameState.restore_points()[0]
	_check(point.reason == "checkpoint" and point.slot == 0 and point.debt == GameState.rig_debt
		and str(point.saved_at).length() >= 16, "a restore point records reason, slot, debt and the real time")
	_check(FileAccess.file_exists(GameState._restore_file(point.index))
		and not FileAccess.file_exists(GameState._restore_file(point.index) + ".tmp"), "written through a temp file")
	SETTINGS.restore_points = 6
	for day in range(5, 13):
		_point_at(day)
	_check(_days() == [12, 11, 10, 9, 8, 7], "at six, still the newest six: %s" % str(_days()))
	SETTINGS.restore_points = 3


func _check_count_setting() -> void:
	SETTINGS.restore_points = 6
	var panel: Node = SETTINGS_PANEL.new()
	add_child(panel)
	var option: OptionButton = panel.restore_points
	_check(option.item_count == 6 and option.get_item_id(0) == 1 and option.get_item_id(5) == 6, "the setting offers 1 to 6")
	_check(option.get_selected_id() == 6, "the setting shows the current count")
	option.select(option.get_item_index(2))
	option.item_selected.emit(option.get_item_index(2))
	_check(SETTINGS.restore_points == 2 and _days() == [12, 11], "lowering it keeps the newest: %s" % str(_days()))
	SETTINGS.restore_points = 3
	SETTINGS.load_and_apply()
	_check(SETTINGS.restore_points == 2, "the count is saved with the settings")
	panel.free()
	var fresh_panel: Node = SETTINGS_PANEL.new()
	SETTINGS.restore_points = 3
	add_child(fresh_panel)
	_check(fresh_panel.restore_points.get_selected_id() == 3, "default 3 shows as 3")
	fresh_panel.free()


func _check_lines() -> void:
	_check(LOAD_PAGE.lines_for({"day": 5, "slot": 1, "debt": 600}) == PackedStringArray(["Day 5, evening", "Debt left $600"]),
		"an entry with no place and no walls leaves them off")
	var full := LOAD_PAGE.lines_for({"day": 7, "slot": 0, "debt": 520, "location": "Keno's bar", "wall_in": 3})
	_check(full == PackedStringArray(["Keno's bar", "Day 7, day", "Debt wall in 3 days · Debt left $520"]),
		"a full entry: place, day and slot, wall and debt: %s" % str(full))


func _boot(skip_title := false) -> Node:
	await get_tree().process_frame
	if is_instance_valid(_main):
		_main.free()
	GameState.reload_campaign()
	_main = MAIN.instantiate()
	_main.skip_title = skip_title
	get_tree().root.add_child(_main)
	return await _main.shown


func _check_triggers() -> void:
	GameState.clear_restore_points()
	GameState.jump_to_day(4)
	var hub: Node = await _boot(true)
	_check(hub.name == &"Hub", "Day 4 starts in the hub")
	_main._start("offer_canteen")
	await _main.shown
	_check(GameState.restore_points().is_empty(), "an unmarked segment on a normal day makes none")
	_main.debug_skip()
	await _main.shown
	_check(GameState.day == 4 and GameState.slot == 1, "the canteen used the day slot")
	_main._start("offer_rest")
	await _main.shown
	var points := GameState.restore_points()
	_check(points.size() == 1 and points[0].reason == "checkpoint" and points[0].day == 5 and points[0].slot == 0,
		"reaching Day 5 (a checkpoint) makes one: %s" % str(points))
	_main._start("offer_rest")
	await _main.shown
	_check(GameState.restore_points().size() == 1, "only once per checkpoint day")
	# A marked segment: the calendar has none yet, so hand Main a marked one.
	GameState.begin_segment("offer_canteen")
	_main._make_restore_point("big_choice", {"title": "Canteen", "place": "Keno's bar", "restore": "big_choice"})
	points = GameState.restore_points()
	_check(points.size() == 2 and points[0].reason == "big_choice" and points[0].location == "Keno's bar"
		and not points[0].has("wall_in"), "a marked segment's point records its place, no wall without walls")
	var raw := GameState._read_restore(points[0].index)
	_check(raw.state.active_segment == "offer_canteen", "the point holds the segment in play, so loading replays it")
	GameState.jump_to_day(6)
	for seg in CALENDAR.DATA.SEGMENTS.values():
		if seg.has("restore"):
			_check(false, "no real segment is marked yet (story placement is Wesley's)")


func _check_load_from_title() -> void:
	# Points: [big_choice day 5 (canteen in play), checkpoint day 5]. The campaign is at day 6.
	GameState.set_flag("later_choice")
	GameState.save_campaign()
	var title: Node = await _boot()
	_check(not title.buttons["Load"].disabled, "Load is open on the title")
	title.buttons["Load"].pressed.emit()
	var page: Node = title.page
	_check(page.name == &"Load" and page.entries.size() == 2, "Load lists the restore points")
	var checkpoint_entry: Button = page.entries[1]
	_check(checkpoint_entry.get_node("Lines").text == "Day 5, day\nDebt left $%d" % GameState.rig_debt,
		"an entry shows its day and slot and the debt: %s" % checkpoint_entry.get_node("Lines").text)
	_check(checkpoint_entry.get_node("SavedAt").text.length() == 16, "the real date and time sit in the corner")
	checkpoint_entry.pressed.emit()
	var box: Node = title.get_node_or_null("Confirm")
	if not _check(box != null, "choosing one asks first"):
		return
	_check(box.question == "Go back to Day 5?\nEverything after this point will be lost."
		and box.yes_button.text == "Load" and box.no_button.text == "Cancel", "the confirm says what is lost: Load / Cancel")
	box.no_button.pressed.emit()
	await get_tree().process_frame
	_check(GameState.day == 6 and GameState.has_flag("later_choice") and _main.at_title, "Cancel changes nothing")
	checkpoint_entry.pressed.emit()
	title.get_node("Confirm").yes_button.pressed.emit()
	var hub: Node = await _main.shown
	_check(hub.name == &"Hub" and not _main.at_title, "Load resumes play")
	_check(GameState.day == 5 and GameState.slot == 0 and not GameState.has_flag("later_choice"),
		"the game is back at that point")
	GameState.reload_campaign()
	_check(GameState.day == 5 and not GameState.has_flag("later_choice"), "the campaign save was replaced")
	_check(GameState.restore_points().size() == 2, "the other restore points stay")


func _check_load_from_menu() -> void:
	var hub: Node = await _boot(true)
	var pause: Node = _main.pause
	pause.open()
	_check(pause.frame.buttons.has("Load"), "the in-game menu has Load")
	pause.frame.buttons["Load"].pressed.emit()
	var page: Node = pause.frame.page
	page.entries[0].pressed.emit()   # the big choice: the canteen in play
	pause.get_node("Confirm").yes_button.pressed.emit()
	var vn: Node = await _main.shown
	_check(not pause.visible and not get_tree().paused, "the menu closes and the game runs")
	_check(_main.current_id == "offer_canteen" and vn.name != &"Hub", "loading a point before a segment replays it")
	_check(GameState.restore_points().size() == 2, "replaying a restored segment makes no second point")


func _check_empty() -> void:
	GameState.clear_restore_points()
	var title: Node = await _boot()
	title.buttons["Load"].pressed.emit()
	var page: Node = title.page
	_check(page.entries.is_empty() and page.get_node_or_null("Empty") != null, "no restore points: Load says so")


func _check_broken_campaign() -> void:
	_point_at(3)
	var index: int = GameState.restore_points()[0].index
	GameState.load_error = ERR_FILE_CORRUPT
	_check(GameState.load_restore_point(index) == OK and GameState.load_error == OK and GameState.day == 3,
		"a restore point can replace a broken campaign save")
	_check(GameState.load_restore_point(5) == ERR_FILE_NOT_FOUND, "a missing one is refused")


func _check(condition: bool, message: String) -> bool:
	if not condition:
		_failures += 1
		push_error(message)
		print("FAIL  ", message)
	return condition
