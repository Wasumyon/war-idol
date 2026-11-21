extends Node
## Run with --headless --path game res://tests/manual_saves_test.tscn.
##
## Ticket 013: manual save slots. Writing and listing, the Save page and its overwrite
## confirm, a mid-segment save holding the segment start, slots untouched by the restore-point
## count, and loading from the title and from the in-game menu. Scratch files only.

const SETTINGS := preload("res://ui/settings.gd")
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
	_check_files()
	await _check_save_page()
	_check_mid_segment()
	_check_untouched_by_restore_points()
	await _check_load_from_menu()
	await _check_load_from_title()
	await _finish()


func _setup() -> void:
	_check(GameState._restore_base.contains("restore-test-"), "a test run keeps saves in a scratch place")
	_save_path = OS.get_temp_dir().path_join("war-idol-manual-campaign-test-%d.save" % OS.get_process_id())
	DirAccess.remove_absolute(_save_path)
	GameState._save_path = _save_path
	GameState.debug_first_shot = false
	GameState.reload_campaign()
	_real_settings_path = SETTINGS.path
	_real_count = SETTINGS.restore_points
	SETTINGS.path = OS.get_temp_dir().path_join("war-idol-manual-settings-test-%d.cfg" % OS.get_process_id())
	SETTINGS.restore_points = 3
	GameState.clear_restore_points()
	GameState.clear_manual_saves()
	GameState.new_campaign()


func _finish() -> void:
	await get_tree().process_frame
	if is_instance_valid(_main):
		_main.free()
	get_tree().paused = false
	GameState.clear_restore_points()
	GameState.clear_manual_saves()
	DirAccess.remove_absolute(_save_path)
	DirAccess.remove_absolute(SETTINGS.path)
	SETTINGS.path = _real_settings_path
	SETTINGS.restore_points = _real_count
	print("Manual saves test: %d failure(s)" % _failures)
	get_tree().quit(int(_failures > 0))


func _boot(skip_title := false) -> Node:
	await get_tree().process_frame
	if is_instance_valid(_main):
		_main.free()
	GameState.reload_campaign()
	_main = MAIN.instantiate()
	_main.skip_title = skip_title
	get_tree().root.add_child(_main)
	return await _main.shown


func _check_files() -> void:
	_check(GameState.MANUAL_SLOTS == 6, "six manual slots")
	var saves := GameState.manual_saves()
	_check(saves.size() == 6 and saves.all(func(s: Dictionary) -> bool: return s.is_empty()), "all six start empty")
	GameState.jump_to_day(4)
	_check(GameState.save_manual(2, {"location": "The bar"}) == OK, "a save into slot 2 succeeds")
	saves = GameState.manual_saves()
	_check(saves[0].is_empty() and saves[2].is_empty() and not saves[1].is_empty(), "only slot 2 is filled")
	var meta: Dictionary = saves[1]
	_check(meta.index == 2 and meta.reason == "manual" and meta.day == 4 and meta.slot == 0
		and meta.debt == GameState.rig_debt and meta.location == "The bar" and str(meta.saved_at).length() >= 16,
		"it records the day, slot, debt, place and real time: %s" % str(meta))
	_check(FileAccess.file_exists(GameState._manual_file(2)) and not FileAccess.file_exists(GameState._manual_file(2) + ".tmp"),
		"written through a temp file")
	_check(GameState.save_manual(0) != OK and GameState.save_manual(7) != OK, "slots outside 1 to 6 are refused")
	GameState.jump_to_day(9)
	_check(GameState.load_manual(2) == OK and GameState.day == 4, "loading slot 2 brings back Day 4")
	_check(GameState.load_manual(3) == ERR_FILE_NOT_FOUND, "an empty slot cannot be loaded")
	GameState.clear_manual_saves()


func _check_save_page() -> void:
	GameState.jump_to_day(4)
	await _boot(true)
	var pause: Node = _main.pause
	pause.open()
	_check(pause.frame.buttons.has("Save") and pause.frame.buttons.has("Load"), "the in-game menu has Save and Load")
	pause.frame.buttons["Save"].pressed.emit()
	var page: Node = pause.frame.page
	_check(page.name == &"Save" and page.slots.size() == 6, "the Save page lists six slots")
	_check(page.slots[0].get_node("Lines").text.contains("Empty slot"), "an empty slot says so")
	_check(page.get_node_or_null("Note") == null, "in the hub there is no scene note")
	page.slots[0].pressed.emit()
	_check(pause.get_node_or_null("Confirm") == null, "an empty slot saves without asking")
	_check(not GameState.manual_saves()[0].is_empty() and GameState.manual_saves()[0].day == 4, "choosing a slot saves there")
	page = pause.frame.page
	_check(page.slots[0].get_node("Lines").text == "Slot 1\nDay 4, day\nDebt left $%d" % GameState.rig_debt,
		"the page now shows the save: %s" % page.slots[0].get_node("Lines").text)
	# Overwrite: ask first; Cancel keeps the old save, Overwrite replaces it.
	GameState.jump_to_day(6)
	page.slots[0].pressed.emit()
	var box: Node = pause.get_node_or_null("Confirm")
	if not _check(box != null, "a filled slot asks first"):
		return
	_check(box.question == "Overwrite this save?", "the confirm says Overwrite this save?")
	box.no_button.pressed.emit()
	await get_tree().process_frame
	_check(GameState.manual_saves()[0].day == 4, "Cancel keeps the old save")
	pause.frame.page.slots[0].pressed.emit()
	pause.get_node("Confirm").yes_button.pressed.emit()
	await get_tree().process_frame
	_check(GameState.manual_saves()[0].day == 6, "Overwrite replaces it")
	pause.close()
	GameState.clear_manual_saves()


## A save made mid-segment holds the start of that segment, not what changed since.
func _check_mid_segment() -> void:
	GameState.jump_to_day(4)
	GameState.begin_segment("offer_canteen")
	var before := GameState.money
	GameState.set_flag("mid_scene")
	GameState.money += 500
	_check(GameState.save_manual(5) == OK, "saving mid-segment works")
	GameState.money = before
	GameState.flags.erase("mid_scene")
	_check(GameState.load_manual(5) == OK, "and loads")
	_check(GameState.active_segment == "offer_canteen" and not GameState.has_flag("mid_scene") and GameState.money == before,
		"it holds the segment start: the segment is in play, nothing from the scene is kept")
	GameState.clear_manual_saves()


func _check_untouched_by_restore_points() -> void:
	GameState.jump_to_day(7)
	GameState.save_manual(1)
	GameState.save_manual(6)
	SETTINGS.restore_points = 1
	for day in [8, 9, 10, 11]:
		GameState.jump_to_day(day)
		GameState.make_restore_point("checkpoint")
	_check(GameState.restore_points().size() == 1, "the restore points rotate to the count")
	var saves := GameState.manual_saves()
	_check(not saves[0].is_empty() and not saves[5].is_empty() and saves[0].day == 7, "the manual saves are untouched")
	GameState.clear_restore_points()
	_check(not GameState.manual_saves()[0].is_empty(), "clearing the restore points leaves the manual saves")
	SETTINGS.restore_points = 3


func _check_load_from_menu() -> void:
	GameState.clear_manual_saves()
	GameState.jump_to_day(5)
	GameState.save_manual(3)
	GameState.make_restore_point("checkpoint")
	GameState.jump_to_day(8)
	await _boot(true)
	var pause: Node = _main.pause
	pause.open()
	pause.frame.buttons["Load"].pressed.emit()
	var page: Node = pause.frame.page
	_check(page.saves.size() == 1 and page.entries.size() == 1, "Load has one save and one autosave")
	_check(page.find_child("SavesHeading", true, false) != null and page.find_child("AutosavesHeading", true, false) != null,
		"two sections: Saves and Autosaves")
	_check(page.saves[0].get_node("Lines").text == "Slot 3\nDay 5, day\nDebt left $%d" % GameState.rig_debt,
		"a saved entry names its slot: %s" % page.saves[0].get_node("Lines").text)
	page.saves[0].pressed.emit()
	var box: Node = pause.get_node_or_null("Confirm")
	if not _check(box != null, "choosing a save asks first"):
		return
	_check(box.question == "Go back to Day 5?\nYour current progress will be lost.", "the same words as a restore point")
	pause.get_node("Confirm").yes_button.pressed.emit()
	await _main.shown
	_check(not pause.visible and not get_tree().paused, "the menu closes and the game runs")
	_check(GameState.day == 5, "the game is back at the save")
	_check(not GameState.manual_saves()[2].is_empty() and GameState.restore_points().size() == 1, "no other save was deleted")


func _check_load_from_title() -> void:
	GameState.jump_to_day(9)
	var title: Node = await _boot()
	_check(not title.buttons.has("Save"), "the title has no Save")
	title.buttons["Load"].pressed.emit()
	var page: Node = title.page
	_check(page.saves.size() == 1, "the title's Load lists the saves")
	page.saves[0].pressed.emit()
	title.get_node("Confirm").yes_button.pressed.emit()
	var hub: Node = await _main.shown
	_check(hub.name == &"Hub" and not _main.at_title and GameState.day == 5, "loading from the title resumes play at the save")
	GameState.reload_campaign()
	_check(GameState.day == 5, "the campaign save was replaced")


func _check(condition: bool, message: String) -> bool:
	if not condition:
		_failures += 1
		push_error(message)
		print("FAIL  ", message)
	return condition
