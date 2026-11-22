extends Node
## Run with --headless --path game res://tests/vn_segment_test.tscn.  Ticket 017.
##
## The engine VN wrapper (story/vn_segment.tscn): every scene file plays to its end through it;
## the F9 debug chain plays the Day 1 opening and writes nothing; the Day 1 campaign path saves
## between files, hands "@ call first_shot" to Main and opens the phone receipt on "@ call phone".
## GameState saves go to a scratch file.

const SEGMENT := preload("res://story/vn_segment.tscn")
const PLAYER := preload("res://vn_engine/vn.gd")
const DIRS := ["res://story/scenes/", "res://story/scenes/placeholder/"]

var _failures := 0
var _save_path := ""
var _fresh: Dictionary


func _ready() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> bool:
	if not ok:
		_failures += 1
		push_error(what)
	return ok


func _run() -> void:
	var defaults: Node = GameState.get_script().new()
	_fresh = defaults._snapshot()
	defaults.free()
	_save_path = OS.get_temp_dir().path_join("war-idol-vn-segment-test-%d.save" % OS.get_process_id())
	DirAccess.remove_absolute(_save_path)
	GameState._save_path = _save_path
	GameState.load_error = OK
	GameState.has_checkpoint = false
	GameState.debug_first_shot = false
	GameState._restore(_fresh.duplicate(true))

	var game: Node = get_node("/root/Game")
	_check(game.config.debug_jump_key == "Shift+F1" and game.config.debug_staging_key == "Shift+F2"
		and game.config.debug_script_edit_key == "Shift+F3", "the engine's debug tools are on Shift+F1/F2/F3")
	_check(game.config.custom_verbs.has("file"), "@ file reaches War Idol as a custom verb")
	_check(not game.config.strip_dialogue_quotes, "quote marks stay as written")

	await _each_scene_to_the_end()
	await _debug_chain()
	await _campaign()

	DirAccess.remove_absolute(_save_path)
	print("VN segment test: %d failure(s)" % _failures)
	get_tree().quit(int(_failures > 0))


# ---------------------------------------------------------------------------
func _each_scene_to_the_end() -> void:
	for dir in DIRS:
		var names := DirAccess.get_files_at(dir)
		names.sort()
		for f in names:
			if not f.ends_with(".txt"):
				continue
			var path: String = dir + f
			var seg: Node = SEGMENT.instantiate()
			seg.begin({"file": path})
			add_child(seg)
			if path == DIRS[0] + "00_prologue.txt":
				_check(seg.player.music_player.bus == &"Music" and seg.player.sfx_player.bus == &"SFX",
					"the engine VN's music plays on Music, its effects on SFX")
				_check(seg.get_node("QuickMenu/History") != null and seg.get_node("QuickMenu/Skip") != null
					and seg.get_node("QuickMenu/Auto") != null and seg.get_node("QuickMenu/Menu") != null, "the quick menu is there")
				var auto: Button = seg.get_node("QuickMenu/Auto")
				auto.button_pressed = true
				_check(seg.player.auto_forward, "the quick menu's Auto turns on the engine's auto-forward")
				auto.button_pressed = false
				_check(not seg.player.auto_forward, "... and off")
				var skip: Button = seg.get_node("QuickMenu/Skip")
				skip.button_pressed = true
				_check(seg.player.skip_mode == PLAYER.SKIP_READ, "the quick menu's Skip skips read lines")
				skip.button_pressed = false
			var out: Dictionary = await _drive(seg)
			_check(out.has("finished"), "%s plays to its end through the wrapper" % f)
			var result: Dictionary = out.get("finished", {})
			_check(str(result.get("file", "")) == path and result.has("vn_state"), "%s: the result names the file and carries vn_state" % f)
			seg.queue_free()
			await get_tree().process_frame
	_check(not FileAccess.file_exists(_save_path), "playing single files writes no save")


## The F9 dry run: the five Day 1 scenes in a row, the first shot skipped as a capture.
func _debug_chain() -> void:
	GameState._restore(_fresh.duplicate(true))
	var seg: Node = SEGMENT.instantiate()
	seg.begin({"files": Array(GameState.chapters), "first_shot": "capture", "dry_run": true})
	add_child(seg)
	var out: Dictionary = await _drive(seg, "Debugger")
	_check(out.has("finished"), "the Day 1 chain plays to the end")
	_check(out.get("phone_opened", 0) == 1, "the chain opens the phone receipt once, in 04")
	_check(out.get("name_entered", 0) >= 1, "the chain asks for the name")
	_check(out.get("aftermath_first", "").contains("Right in the frame"),
		"04 starts at first_shot_capture (got '%s')" % out.get("aftermath_first", ""))
	var state: Dictionary = out.get("finished", {}).get("vn_state", {})
	_check(str(state.get("player_name", "")) == "Debugger", "the name entered is in the result")
	_check(GameState.player_name == "" and GameState.chapter_index == 0, "a dry run leaves GameState alone")
	_check(not FileAccess.file_exists(_save_path), "a dry run writes no save")
	seg.queue_free()
	await get_tree().process_frame


## Day 1 as the calendar will play it (stage 4): 03 asks for the name and the first shot;
## after the shot, 04 starts at the outcome's label and opens the phone.
func _campaign() -> void:
	GameState._restore(_fresh.duplicate(true))
	GameState.chapter_index = GameState.FIRST_SHOT_CHAPTER
	_check(GameState.save_campaign() == OK, "scratch campaign saved")
	var seg: Node = SEGMENT.instantiate()
	seg.begin({})
	add_child(seg)
	var out: Dictionary = await _drive(seg, "Tester")
	_check(out.get("call", "") == "first_shot", "the campaign hands the first shot to Main")
	_check(GameState.first_shot_pending and GameState.player_name == "Tester",
		"the shot request is saved with the name entered")
	GameState.load_campaign()
	_check(GameState.player_name == "Tester" and GameState.first_shot_pending, "... and it is on disk")
	seg.queue_free()
	await get_tree().process_frame

	_check(GameState.record_first_shot(false) == OK, "the shot records a miss")
	seg = SEGMENT.instantiate()
	seg.begin({})
	add_child(seg)
	out = await _drive(seg)
	_check(out.get("aftermath_first", "").contains("there it goes"), "04 starts at first_shot_miss")
	_check(out.get("phone_opened", 0) == 1, "the receipt opens on @ call phone, once")
	_check(out.has("finished") and GameState.chapter_index == GameState.chapters.size(),
		"the opening ends with every chapter done and saved")
	seg.queue_free()
	await get_tree().process_frame


# ---------------------------------------------------------------------------
## Clicks through [seg] like a player: the first choice each time, [name] at name entry,
## the phone closed when it opens. Stops at the end or when the wrapper calls Main.
## Returns {"finished": result, "call": name, "phone_opened": n, "name_entered": n,
## "aftermath_first": the first line shown in 04}.
func _drive(seg: Node, player_name := "Tester") -> Dictionary:
	var out := {"phone_opened": 0, "name_entered": 0}
	seg.finished.connect(func(r: Dictionary) -> void: out["finished"] = r)
	seg.call_requested.connect(func(c: String) -> void: out["call"] = c)
	var p: Control = seg.player
	for i in 30000:
		if out.has("finished") or out.has("call"):
			break
		await get_tree().process_frame
		if seg._path == GameState.chapters[GameState.AFTERMATH_CHAPTER] and not out.has("aftermath_first"):
			var shown: String = p.text_label.text if p.box.visible else p.narration_label.text
			if shown != "":
				out["aftermath_first"] = shown
		if seg.is_phone_open():
			out.phone_opened += 1
			seg._phone._dismiss()
		elif p.name_panel.visible:
			out.name_entered += 1
			p.name_input.text = player_name
			p.name_input.text_submitted.emit(player_name)
		elif p.choices.get_child_count() > 0:
			(p.choices.get_child(0) as Button).pressed.emit()
		else:
			p.advance()
	return out
