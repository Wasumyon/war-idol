extends Node
## Run with --headless --path game res://tests/vn_state_round_trip.tscn.  Ticket 017.
##
## The state copy at the scene's edges (docs/vn_migration_plan.md §4): during an engine scene
## a "+ hype" lives in the engine's copy only, so Main Menu mid-scene throws it away; at the end
## the result's vn_state carries it, and once written back it reaches GameState and the save.
## "@ file" sets its flag in GameState at once (the dossier needs it) but is saved only the same
## way, toasts once, and is safe on a rollback. Also: dossier terms, literal marks and glitch
## spans in the engine's text. Saves go to a scratch file.

const SEGMENT := preload("res://story/vn_segment.tscn")
const VN_GAME := preload("res://autoload/vn_game.gd")
const DATA := preload("res://dossier/dossier_data.gd")
const SCENE := "res://tests/vn_state_scene.txt"

var _failures := 0
var _save_path := ""


func _ready() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> bool:
	if not ok:
		_failures += 1
		push_error(what)
	return ok


func _run() -> void:
	var defaults: Node = GameState.get_script().new()
	var fresh: Dictionary = defaults._snapshot()
	defaults.free()
	_save_path = OS.get_temp_dir().path_join("war-idol-vn-state-test-%d.save" % OS.get_process_id())
	GameState._save_path = _save_path
	GameState.load_error = OK
	GameState.debug_first_shot = false
	GameState._restore(fresh.duplicate(true))
	_check(GameState.save_campaign() == OK, "scratch campaign saved")
	DATA.reload()
	var game: Node = get_node("/root/Game")

	# --- Main Menu mid-scene throws the scene's state away ------------------
	var seg: Node = SEGMENT.instantiate()
	var filed := []
	seg.filed.connect(func(id: String) -> void: filed.append(id))
	seg.begin({"file": SCENE})
	add_child(seg)
	await _frames(3)
	var p: Control = seg.player
	_check(int(game.stats.hype) == 3, "the scene's + hype is in the engine's copy")
	_check(GameState.get_stat("hype") == 0, "... and not in GameState before the scene ends")
	_check(GameState.has_flag("file:placeholder_person") and filed == ["placeholder_person"],
		"@ file sets the flag in GameState at once and toasts")
	_check(p.text_label.text.contains("[url=placeholder_person]"), "the filed entry's term is a link in the line")
	GameState.reload_campaign()
	_check(GameState.get_stat("hype") == 0 and not GameState.has_flag("file:placeholder_person"),
		"Main Menu mid-scene: neither the hype nor the filed entry reached the save")
	seg.queue_free()
	await get_tree().process_frame

	# --- played to the end, the state comes out in the result ---------------
	filed.clear()
	seg = SEGMENT.instantiate()
	seg.filed.connect(func(id: String) -> void: filed.append(id))
	var result := {}
	seg.finished.connect(func(r: Dictionary) -> void: result.merge(r))
	seg.begin({"file": SCENE})
	add_child(seg)
	await _frames(3)
	p = seg.player
	p.advance()
	await _frames(3)
	p.advance()
	await _frames(3)
	_check(p.text_label.text.contains("5*3") and p.text_label.text.contains("[b]not[/b]"),
		"a literal (backslash) star stays a star next to real bold (got '%s')" % p.text_label.text)
	_check(p.roll_back(), "the player can go back a line")
	await _frames(3)
	_check(p.text_label.text.contains("Placeholder Person"), "back on the first line")
	_check(filed == ["placeholder_person"], "going back over @ file does not toast again (%s)" % str(filed))
	for i in 400:
		if not result.is_empty():
			break
		await get_tree().process_frame
		if p.choices.get_child_count() > 0:
			(p.choices.get_child(0) as Button).pressed.emit()
		else:
			if p.text_label.text.contains("visor says"):
				_check(p.text_label.text.contains("[glitch]secret[/glitch]"), "a {{text|flag}} span is glitched")
			p.advance()
	_check(not result.is_empty(), "the fixture plays to its end")
	var state: Dictionary = result.get("vn_state", {})
	_check(int(state.get("stats", {}).get("hype", 0)) == 3 and int(state.get("stats", {}).get("sympathy", 0)) == 2,
		"vn_state carries the hype and the choice's sympathy: %s" % str(state.get("stats", {})))
	_check(bool(state.get("flags", {}).get("file:placeholder_person", false)), "vn_state carries the filed entry")
	_check(GameState.get_stat("hype") == 0 and GameState.get_stat("sympathy") == 0, "GameState is untouched until written back")

	VN_GAME.write_back(state)
	_check(GameState.save_campaign() == OK, "written back and saved")
	GameState.reload_campaign()
	_check(GameState.get_stat("hype") == 3 and GameState.get_stat("sympathy") == 2
		and GameState.has_flag("file:placeholder_person"), "after the segment the hype and the entry are in the save")
	seg.queue_free()
	await get_tree().process_frame

	DirAccess.remove_absolute(_save_path)
	print("VN state round trip test: %d failure(s)" % _failures)
	get_tree().quit(int(_failures > 0))


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame
