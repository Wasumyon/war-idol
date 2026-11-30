extends Node
## Run with --headless --path game res://tests/midscene_saves_test.tscn.
##
## Ticket 019 (migration stage 5): GameState save version 3 with vn_line, upgrade from
## version 2 (campaign, manual slots, restore points), mid-scene Esc -> Save -> Load
## reopening on the exact line with its picture, music, Hype and filed entries, edited
## scenes restarting from the top (CHAPTER_UPDATED), and clearing vn_line on advance.
## Scratch files only.

const MAIN := preload("res://main/main.tscn")
const SEGMENT := preload("res://story/vn_segment.tscn")
const VN_SAVE := preload("res://vn_engine/vn_save.gd")
const VN_GAME := preload("res://autoload/vn_game.gd")
const DATA := preload("res://dossier/dossier_data.gd")
const SETTINGS := preload("res://ui/settings.gd")
const STATE_SCENE := "res://tests/vn_state_scene.txt"
const TEST_MUSIC := "res://minigames/tunnel/art/music/Apex_Prey_Loop.ogg"

var _failures := 0
var _main: Node
var _save_path := ""
var _real_settings_path := ""
var _real_count := 3


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	_setup()
	_check_v2_upgrade()
	await _check_midscene_manual_save_and_load()
	await _check_midscene_hype_and_dossier()
	await _check_restore_point_carries_line()
	await _check_edited_scene_restarts()
	await _check_mismatched_line_falls_back()
	await _check_save_note_and_uncapturable()
	await _finish()


func _setup() -> void:
	_check(GameState._restore_base.contains("restore-test-"), "test run keeps slots in a scratch place")
	_save_path = OS.get_temp_dir().path_join("war-idol-midscene-test-%d.save" % OS.get_process_id())
	DirAccess.remove_absolute(_save_path)
	GameState._save_path = _save_path
	GameState.debug_first_shot = false
	GameState.reload_campaign()
	_real_settings_path = SETTINGS.path
	_real_count = SETTINGS.restore_points
	SETTINGS.path = OS.get_temp_dir().path_join("war-idol-midscene-settings-test-%d.cfg" % OS.get_process_id())
	SETTINGS.restore_points = 3
	GameState.clear_restore_points()
	GameState.clear_manual_saves()
	GameState.new_campaign()
	DATA.reload()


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
	print("Mid-scene saves test: %d failure(s)" % _failures)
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


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


## Clicks until the engine moves off the current beat (first click may finish typing).
func _next_beat(p: Control) -> void:
	var before: String = p.line_id()
	for i in 12:
		p.advance()
		await _frames(2)
		if p.line_id() != before:
			return


## Version 2 saves (campaign, manual slot, restore point) upgrade to version 3 with vn_line = {}.
func _check_v2_upgrade() -> void:
	_check(GameState.SAVE_VERSION == 3, "GameState save version is 3")
	var v2 := GameState._snapshot()
	v2.version = 2
	v2.day = 4
	v2.active_segment = "offer_canteen"
	v2.erase("vn_line")
	var f := FileAccess.open(_save_path, FileAccess.WRITE)
	f.store_var(v2)
	f.close()
	GameState.reload_campaign()
	_check(GameState.load_error == OK and GameState.day == 4 and GameState.active_segment == "offer_canteen"
		and GameState.vn_line.is_empty(), "a version 2 campaign save upgrades and loads with empty vn_line")

	# Version 2 manual slot and restore point files load cleanly too.
	var meta := {"serial": 1, "reason": "manual", "day": 3, "slot": 1, "debt": 600, "saved_at": "2026-11-22T10:00:00"}
	var slot_v2 := v2.duplicate(true)
	slot_v2.day = 3
	slot_v2.slot = 1
	_check(GameState._write_slot(GameState._manual_file(4), meta, slot_v2) == OK, "wrote a v2 manual slot")
	_check(GameState.load_manual(4) == OK and GameState.day == 3 and GameState.slot == 1 and GameState.vn_line.is_empty(),
		"a version 2 manual slot upgrades and loads")
	meta.reason = "checkpoint"
	slot_v2.day = 5
	slot_v2.slot = 0
	_check(GameState._write_slot(GameState._restore_file(2), meta, slot_v2) == OK, "wrote a v2 restore point")
	_check(GameState.load_restore_point(2) == OK and GameState.day == 5 and GameState.vn_line.is_empty(),
		"a version 2 restore point upgrades and loads")
	GameState.clear_manual_saves()
	GameState.clear_restore_points()


## Esc -> Save mid-scene in 00_prologue.txt (with stomp.webp picture + music), quit, Load
## from Title: reopens on the exact line with the same picture and music; advancing clears vn_line.
func _check_midscene_manual_save_and_load() -> void:
	GameState.new_campaign()
	GameState.done_segments = {GameState.OPENER_SEGMENT: 1}
	GameState.active_segment = "d01_opening"
	GameState.chapter_index = 0   # 00_prologue.txt (has leg_pool.webp and stomp.webp)
	GameState.save_campaign()

	var vn: Node = await _boot(true)
	if not _check(vn.name == &"VnSegment", "00_prologue starts in VnSegment"):
		return
	var p: Control = vn.player
	# Advance until @ img stomp is active, then one beat past it so presentation comes from the save.
	var reached := false
	for step in 500:
		await get_tree().process_frame
		if p.bg_image.texture != null and p.bg_image.texture.resource_path.contains("stomp") and p.can_capture():
			reached = true
			break
		p.advance()
	if not _check(reached, "reached @ img stomp in 00_prologue"):
		return
	await _next_beat(p)
	# Play a real audio stream on music_player so we also verify music survives paused Esc -> Save.
	p.music_player.stream = load(TEST_MUSIC)
	p.music_player.play()
	await _frames(2)

	var saved_beat: String = p.line_id()
	var saved_text: String = p.narration_label.text
	var saved_bg: String = p.bg_image.texture.resource_path if p.bg_image.texture else ""
	var saved_music: String = p.music_player.stream.resource_path if p.music_player.stream else ""
	_check(saved_beat != "" and saved_text != "" and saved_bg.contains("stomp") and saved_music == TEST_MUSIC,
		"mid-scene beat ready to save (beat=%s, bg=%s, music=%s)" % [saved_beat, saved_bg, saved_music])

	# Real Esc -> Save flow while paused.
	var pause: Node = _main.pause
	pause.open()
	_check(get_tree().paused, "in-game menu pauses the tree")
	pause.frame.buttons["Save"].pressed.emit()
	await get_tree().process_frame
	var page: Node = pause.frame.page
	_check(page.name == &"Save" and page.get_node_or_null("Note") == null,
		"mid-VN on a capturable line, Save page does not claim it restarts from the start")
	page.slots[0].pressed.emit()
	await get_tree().process_frame
	pause.close()

	var raw := GameState._read_slot(GameState._manual_file(1))
	_check(not raw.is_empty() and raw.state.version == 3 and not raw.state.vn_line.is_empty(),
		"slot 1 holds a v3 state with a captured vn_line")
	_check(str(raw.state.vn_line.get("beat", "")) == saved_beat,
		"captured beat matches (%s vs %s)" % [str(raw.state.vn_line.get("beat", "")), saved_beat])
	_check(str(raw.state.vn_line.get("music", "")) == saved_music,
		"music was captured even while paused (%s vs %s)" % [str(raw.state.vn_line.get("music", "")), saved_music])
	_check(str(raw.state.vn_line.get("background", "")) == saved_bg,
		"background image was captured (%s)" % str(raw.state.vn_line.get("background", "")))

	# Simulate quitting and moving the campaign elsewhere before loading Slot 1 from Title.
	GameState.jump_to_day(6)
	var game: Node = get_node("/root/Game")
	game.reset()
	var title: Node = await _boot(false)
	_check(title.name == &"Title", "relaunch opens on the title")
	title.buttons["Load"].pressed.emit()
	await get_tree().process_frame
	var load_page: Node = title.page
	load_page.saves[0].pressed.emit()
	title.get_node("Confirm").yes_button.pressed.emit()
	vn = await _main.shown
	await _frames(3)
	if not _check(vn.name == &"VnSegment", "loading Slot 1 reopens the VN segment"):
		return
	p = vn.player
	_check(vn.restore_issue == "", "restored cleanly with no issue (got '%s')" % vn.restore_issue)
	_check(p.line_id() == saved_beat and p.narration_label.text.contains("calf like a tree trunk"),
		"reopened on the exact line (got beat=%s text='%s')" % [p.line_id(), p.narration_label.text])
	_check(p.bg_image.texture != null and p.bg_image.texture.resource_path == saved_bg,
		"same background picture restored")
	_check(p.music_player.stream != null and p.music_player.stream.resource_path == saved_music and p.music_player.playing,
		"same music restored and playing")

	# Continue after relaunch also keeps the loaded mid-scene line until the chapter advances.
	vn = await _boot(true)
	await _frames(2)
	_check(vn.player.line_id() == saved_beat, "relaunch/Continue stays on the loaded mid-scene line")

	# Advancing the chapter clears vn_line so the next file starts from its top.
	_check(GameState.advance_chapter() == OK and GameState.vn_line.is_empty(),
		"advance_chapter clears vn_line")
	GameState.clear_manual_saves()


## Mid-scene Hype and @ file survive save/load and write back when the scene finishes.
func _check_midscene_hype_and_dossier() -> void:
	GameState.new_campaign()
	GameState.jump_to_day(2)
	GameState.begin_segment("offer_canteen")
	var game: Node = get_node("/root/Game")

	var seg: Node = SEGMENT.instantiate()
	seg.begin({"file": STATE_SCENE})
	add_child(seg)
	await _frames(3)
	# Beat 0 has @ file placeholder_person and + hype 3. Advance to beat 1 (5*3).
	await _next_beat(seg.player)
	_check(int(game.stats.hype) == 3 and seg.player.text_label.text.contains("5*3"),
		"at beat 1 with hype 3 (got '%s', hype=%d)" % [seg.player.text_label.text, int(game.stats.hype)])
	var captured: Dictionary = seg.capture_line()
	_check(not captured.is_empty() and int(captured.state.stats.hype) == 3, "capture holds hype 3")
	_check(GameState.save_manual(2, {"location": "Fixture"}, captured) == OK, "saved fixture into slot 2")
	seg.queue_free()
	await get_tree().process_frame

	# Wipe live state and reload slot 2.
	GameState.jump_to_day(8)
	game.reset()
	_check(GameState.load_manual(2) == OK and not GameState.vn_line.is_empty(), "loaded slot 2")
	_check(GameState.get_stat("hype") == 0 and not GameState.has_flag("file:placeholder_person"),
		"campaign state on disk is still segment-start before finishing the scene")

	var filed := []
	var result := {}
	seg = SEGMENT.instantiate()
	seg.filed.connect(func(id: String) -> void: filed.append(id))
	seg.finished.connect(func(r: Dictionary) -> void: result.merge(r))
	seg.begin({"file": STATE_SCENE, "vn_line": GameState.vn_line})
	add_child(seg)
	await _frames(3)
	_check(seg.restore_issue == "", "fixture restored cleanly")
	_check(seg.player.text_label.text.contains("5*3"), "reopened on beat 1 (got '%s')" % seg.player.text_label.text)
	_check(int(game.stats.hype) == 3, "mid-scene Hype restored to Game (got %d)" % int(game.stats.hype))
	_check(GameState.has_flag("file:placeholder_person") and filed.is_empty(),
		"earlier @ file entry is filed in memory for dossier links without re-toasting")

	# Finish the scene (picking choice 0: + sympathy 2) and verify write-back clears vn_line.
	for step in 200:
		if not result.is_empty():
			break
		await get_tree().process_frame
		if seg.player.choices.get_child_count() > 0:
			(seg.player.choices.get_child(0) as Button).pressed.emit()
		else:
			seg.player.advance()
	_check(not result.is_empty(), "restored fixture plays to its end")
	VN_GAME.write_back(result.get("vn_state", {}))
	_check(GameState.complete_segment("offer_canteen", {}, 1) == OK, "complete_segment commits")
	GameState.reload_campaign()
	_check(GameState.get_stat("hype") == 3 and GameState.get_stat("sympathy") == 2
		and GameState.has_flag("file:placeholder_person") and GameState.vn_line.is_empty(),
		"mid-scene Hype, post-load Sympathy and @ file survive completion and vn_line is cleared")
	seg.queue_free()
	await get_tree().process_frame
	GameState.clear_manual_saves()


## Restore points also carry vn_line through _write_slot / _load_slot_data.
func _check_restore_point_carries_line() -> void:
	GameState.clear_restore_points()
	GameState.new_campaign()
	GameState.jump_to_day(2)
	GameState.begin_segment("offer_canteen")
	var seg: Node = SEGMENT.instantiate()
	seg.begin({"file": STATE_SCENE})
	add_child(seg)
	await _frames(3)
	await _next_beat(seg.player)
	var line: Dictionary = seg.capture_line()
	seg.queue_free()
	await get_tree().process_frame

	_check(GameState.make_restore_point("big_choice", {"location": "Fixture"}, line) == OK,
		"restore point saved with vn_line")
	var idx: int = GameState.restore_points()[0].index
	GameState.jump_to_day(9)
	_check(GameState.load_restore_point(idx) == OK and str(GameState.vn_line.get("beat", "")) == str(line.beat),
		"loading the restore point brings back vn_line")
	GameState.clear_restore_points()


## An edited scene (script_hash mismatch -> CHAPTER_UPDATED) restarts from the top without
## double-applying beat 0's Hype, while keeping player_name.
func _check_edited_scene_restarts() -> void:
	GameState.new_campaign()
	GameState.jump_to_day(2)
	GameState.begin_segment("offer_canteen")
	var game: Node = get_node("/root/Game")

	var seg: Node = SEGMENT.instantiate()
	seg.begin({"file": STATE_SCENE})
	add_child(seg)
	await _frames(3)
	game.player_name = "EditedPilot"
	await _next_beat(seg.player)
	var edited_line: Dictionary = seg.capture_line()
	seg.queue_free()
	await get_tree().process_frame

	# Simulate the scene file having been edited since the save was written.
	edited_line["script_hash"] = "edited_since_save"
	GameState.reload_campaign()   # clears in-memory file:placeholder_person
	game.reset()

	var filed := []
	seg = SEGMENT.instantiate()
	seg.filed.connect(func(id: String) -> void: filed.append(id))
	seg.begin({"file": STATE_SCENE, "vn_line": edited_line})
	add_child(seg)
	await _frames(3)
	_check(seg.restore_issue == VN_SAVE.CHAPTER_UPDATED,
		"edited scene reports CHAPTER_UPDATED (got '%s')" % seg.restore_issue)
	_check(seg.player.text_label.text.contains("Placeholder Person"),
		"edited scene restarted from beat 0 (got '%s')" % seg.player.text_label.text)
	_check(int(game.stats.hype) == 3,
		"beat 0's + hype applied once, not doubled (got %d)" % int(game.stats.hype))
	_check(game.player_name == "EditedPilot", "saved player name kept on restart")
	_check(filed == ["placeholder_person"], "beat 0's @ file ran once on restart (%s)" % str(filed))
	seg.queue_free()
	await get_tree().process_frame


## A corrupted or mismatched vn_line falls back cleanly to the start of the scene.
func _check_mismatched_line_falls_back() -> void:
	GameState.new_campaign()
	GameState.jump_to_day(2)
	GameState.begin_segment("offer_canteen")
	var seg: Node = SEGMENT.instantiate()
	seg.begin({"file": STATE_SCENE, "vn_line": {"version": 1, "chapter": "res://story/scenes/00_prologue.txt", "beat": "0"}})
	add_child(seg)
	await _frames(3)
	_check(seg.restore_issue != "" and seg.player.text_label.text.contains("Placeholder Person"),
		"mismatched vn_line falls back to beat 0")
	seg.queue_free()
	await get_tree().process_frame


## In a minigame (or when a VN line cannot be captured, e.g. name entry), the Save page
## shows the segment-start note and saves with empty vn_line.
func _check_save_note_and_uncapturable() -> void:
	GameState.new_campaign()
	var opener: Node = await _boot(true)
	_check(opener.name == &"Opener", "fresh campaign starts on Opener minigame")
	var pause: Node = _main.pause
	pause.open()
	pause.frame.buttons["Save"].pressed.emit()
	await get_tree().process_frame
	_check(pause.frame.page.get_node_or_null("Note") != null,
		"in a minigame, Save page still says it saves at the start")
	pause.frame.page.slots[0].pressed.emit()
	await get_tree().process_frame
	pause.close()
	var raw := GameState._read_slot(GameState._manual_file(1))
	_check(not raw.is_empty() and raw.state.vn_line.is_empty(), "minigame save carries empty vn_line")

	# In a VN at name entry (03_car.txt), can_capture_line() is false so Save shows the note and saves {}.
	GameState.new_campaign()
	GameState.done_segments = {GameState.OPENER_SEGMENT: 1}
	GameState.active_segment = "d01_opening"
	GameState.chapter_index = 3   # 03_car.txt has @ input_name
	GameState.save_campaign()
	var vn: Node = await _boot(true)
	var hit_name := false
	for step in 200:
		await get_tree().process_frame
		if vn.player.name_panel.visible:
			hit_name = true
			break
		vn.player.advance()
	if _check(hit_name, "reached @ input_name in 03_car.txt"):
		_check(not _main.can_capture_vn_line(), "cannot capture while name entry is open")
		pause = _main.pause
		pause.open()
		pause.frame.buttons["Save"].pressed.emit()
		await get_tree().process_frame
		_check(pause.frame.page.get_node_or_null("Note") != null,
			"during name entry, Save page shows the start-of-scene note")
		pause.frame.page.slots[1].pressed.emit()
		await get_tree().process_frame
		pause.close()
		raw = GameState._read_slot(GameState._manual_file(2))
		_check(not raw.is_empty() and raw.state.vn_line.is_empty(),
			"save made during name entry stores empty vn_line")
	GameState.clear_manual_saves()


func _check(condition: bool, message: String) -> bool:
	if not condition:
		_failures += 1
		push_error(message)
		print("FAIL  ", message)
	return condition
