extends Node
## Run with --headless --path game res://tests/vn_engine_from_main.tscn.  Ticket 017.
##
## F9: Main plays a scene through the engine VN wrapper from the hub (Main.debug_vn), the
## scene ends, and Main is back at the hub with the day, slot, save and flags untouched.

const MAIN := preload("res://main/main.tscn")

var _fails := 0


func _ready() -> void:
	_run.call_deferred()


func _check(c: bool, name: String) -> void:
	if not c:
		_fails += 1
	print(("PASS " if c else "FAIL ") + name)


func _run() -> void:
	get_tree().create_timer(60.0, true, false, true).timeout.connect(func() -> void:
		print("FAIL timed out")
		get_tree().quit(2))
	var save_path := OS.get_temp_dir().path_join("war-idol-vn-main-%d.save" % OS.get_process_id())
	GameState._save_path = save_path
	GameState.load_error = OK
	GameState.has_checkpoint = false
	GameState.debug_first_shot = false
	GameState.jump_to_day(2)
	var main: Node = MAIN.instantiate()
	main.skip_title = true
	get_tree().root.add_child(main)
	var hub: Node = await main.shown
	_check(hub.name == &"Hub", "Main opens on the hub")
	var day := GameState.day
	var slot := GameState.slot
	var saved := FileAccess.get_file_as_bytes(save_path)

	main.debug_vn(["res://story/scenes/placeholder/offer_canteen.txt"], "capture")
	var seg: Node = await main.shown
	_check(seg.name == &"VnSegment" and main.current_id == "debug:vn", "F9 shows the engine VN")
	_check(seg.get_parent() == main.story, "it plays on the Story layer")
	main.debug_skip()
	await get_tree().process_frame
	_check(main.current == seg, "Skip segment leaves the debug VN alone")
	GameState.set_flag("debug_vn_scratch")   # as a scene's "@ file" would, in memory only

	var p: Control = seg.player
	var ended := [false]
	seg.finished.connect(func(_r: Dictionary) -> void: ended[0] = true)
	for i in 2000:
		if ended[0]:
			break
		await get_tree().process_frame
		if p.choices.get_child_count() > 0:
			(p.choices.get_child(0) as Button).pressed.emit()
		else:
			p.advance()
	_check(ended[0], "the scene plays to its end")
	var back: Node = await main.shown
	_check(back.name == &"Hub" and main.current_id == "", "the scene ends and Main is back at the hub")
	_check(GameState.day == day and GameState.slot == slot, "day and slot are untouched")
	_check(FileAccess.get_file_as_bytes(save_path) == saved, "the save file is untouched")
	_check(not GameState.has_flag("debug_vn_scratch"), "what the scene changed in memory is thrown away")

	DirAccess.remove_absolute(save_path)
	print("%d failure(s)" % _fails)
	get_tree().quit(1 if _fails > 0 else 0)
