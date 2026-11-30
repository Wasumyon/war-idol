extends Control
## War Idol's VN segment on the shared engine (ticket 017; plan: docs/vn_migration_plan.md §5).
## It holds the engine's player (res://vn_engine/vn.tscn) and puts War Idol's own pieces on
## top: the phone and its button, the quick menu (History, Skip, Auto, Menu), the History feed,
## the dossier ("@ file", clickable terms) and the first shot hand-off.
##
## Side by side with the old player (story/vn.gd) until migration stage 4: the calendar still
## uses the old one; this one is reached from the debug panel (F9, Main.debug_vn).
##
## begin(args), called before it enters the tree:
##   {"file": path, "label": ""}   one scene file (a calendar VN); result {"file", "vn_state"}
##   {}                            the Day 1 opening: GameState.chapters from chapter_index,
##                                 saving between files, "@ call first_shot" handed to Main
##   {"files": [paths], "first_shot": "capture"|"miss", "dry_run": true}
##                                 a debug chain (F9): nothing is saved; "@ call first_shot"
##                                 skips the minigame and plays on as that outcome
##
## The state: the engine keeps its own copy (stats, flags, name, followers, money, day) while
## a scene plays. It is copied in from GameState here at the start; the result's "vn_state"
## carries it out, and GameState gets it only when the caller writes it back
## (VN_GAME.write_back), so Main Menu mid-scene still throws it all away. "@ file" also sets
## its flag in GameState at once (in memory), so the dossier underlines the term right away.

signal finished(result: Dictionary)
## "@ call first_shot" in the Day 1 opening, once the request is saved. Main swaps the minigame in.
signal call_requested(call_name: String)
## "@ file <id>" filed a new entry. Main forwards it to the dossier's toast.
signal filed(id: String)
## An underlined term was clicked. Main opens the dossier on it.
signal term_clicked(id: String)
## The quick menu's History and Menu. Main opens the in-game menu.
signal history_requested
signal menu_requested

const PLAYER_SCENE := preload("res://vn_engine/vn.tscn")
const PLAYER := preload("res://vn_engine/vn.gd")
const VN_SAVE := preload("res://vn_engine/vn_save.gd")
const VN_GAME := preload("res://autoload/vn_game.gd")
const CAMPAIGN_PHONE := preload("res://ui/phone.gd")
const SETTINGS := preload("res://ui/settings.gd")
const HISTORY := preload("res://ui/history.gd")

## The engine's player. Public for Main and the tests; War Idol only uses its public API.
var player: Control
var mode := "file"          ## "file", "campaign" or "chain"
var dry_run := false        ## true: nothing is written to the save
## Non-empty when restoring a mid-scene save fell back (e.g. VNSave.CHAPTER_UPDATED).
var restore_issue := ""
var _files: Array[String] = []
var _file_index := 0
var _label := ""
var _first_shot := "capture"
var _path := ""             ## the scene file playing
var _saved_line := {}       ## VNSave.capture() passed in by begin({"vn_line": ...})
var _phone: CAMPAIGN_PHONE
var _phone_button: Button
var _quick: HBoxContainer
var _notice: Label
var _receipt_opened := false     ## "@ call phone" opens the receipt once (rollback re-fires calls)
var _phone_call_waiting := false
var _retry: Callable             ## a save that failed; a click tries it again
var _done := false


func begin(args: Dictionary) -> void:
	if args.get("vn_line") is Dictionary:
		_saved_line = (args.vn_line as Dictionary).duplicate(true)
	if args.has("files"):
		mode = "chain"
		for f in args.files:
			_files.append(str(f))
		_first_shot = str(args.get("first_shot", "capture"))
		dry_run = bool(args.get("dry_run", true))
	elif str(args.get("file", "")) != "":
		mode = "file"
		_files = [str(args.file)]
		_label = str(args.get("label", ""))
	else:
		mode = "campaign"


func _game() -> VN_GAME:
	return get_node("/root/Game") as VN_GAME


func _ready() -> void:
	name = "VnSegment"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_game().copy_in()
	_game().text_speed = SETTINGS.text_speed
	var first := _first_file()
	player = PLAYER_SCENE.instantiate()
	if first.path != "":
		player.play_file(first.path, first.label)
		_path = first.path
	if _saved_line.is_empty() or first.path == "":
		_connect_player()
		add_child(player)   # its music plays on Music, its effects on SFX (vn_config.tres)
		player.choices.child_entered_tree.connect(_on_choice_added)
		_build_ui()
	else:
		# Restoring a mid-scene save: let the player initialise without emitting
		# beat 1's calls, directives or history entries, then restore the saved line.
		add_child(player)
		player.choices.child_entered_tree.connect(_on_choice_added)
		_build_ui()
		_connect_player()
		_restore_saved_line(first)
	if first.path == "":
		_end.call_deferred()


func _connect_player() -> void:
	player.finished.connect(_on_player_finished)
	player.call_requested.connect(_on_call)
	player.directive.connect(_on_directive)
	player.link_clicked.connect(func(meta: String) -> void: term_clicked.emit(meta))
	player.backlog_recorded.connect(_on_backlog)
	player.ui_hidden_changed.connect(_on_ui_hidden)
	player.skip_mode_changed.connect(_on_skip_changed)
	player.auto_forward_changed.connect(_on_auto_changed)


func _build_ui() -> void:
	_build_phone()
	_build_quick_menu()
	_notice = Label.new()
	_notice.name = "Notice"
	_notice.position = Vector2(300, 480)
	_notice.hide()
	add_child(_notice)
	_refresh_phone_button()


## True when a mid-scene save can reopen on the exact line on screen.
func can_capture_line() -> bool:
	return not _done and not dry_run and not is_phone_open() and is_instance_valid(player) and player.can_capture()


## Snapshot of the current line (the engine's VNSave.capture), or {} when none can be taken.
func capture_line() -> Dictionary:
	if not can_capture_line():
		return {}
	return VN_SAVE.capture(player)


## Restores a saved mid-scene line (ticket 019). If the scene file was edited since the
## save, the engine's CHAPTER_UPDATED rule restarts the scene from its top.
func _restore_saved_line(first: Dictionary) -> void:
	var saved := _saved_line
	_saved_line = {}
	# Undo any side effects from player._ready()'s throwaway start beat before restoring.
	_game().copy_in()
	_game().visits.clear()
	_game().once_picked.clear()
	if str(saved.get("chapter", "")) != first.path:
		restore_issue = "Saved line belongs to another scene."
		push_warning("VN: %s Starting from the top." % restore_issue)
		player.music_player.stop()
		player.sfx_player.stop()
		player.play_file(first.path, first.label)
		_path = first.path
		_refresh_phone_button()
		return
	var check := VN_SAVE.validate(saved, player)
	if not VN_SAVE.loadable(check):
		restore_issue = check
		push_warning("VN: saved line could not be restored (%s); starting from the top." % check)
		player.music_player.stop()
		player.sfx_player.stop()
		player.play_file(first.path, first.label)
		_path = first.path
		_refresh_phone_button()
		return
	if check == "":
		# Entries filed earlier in this scene live in the saved engine flags; put them in
		# GameState (in memory only, no toast) so the restored line underlines their terms.
		var saved_flags: Variant = saved.get("state", {}).get("flags", {})
		if saved_flags is Dictionary:
			for key in saved_flags:
				if str(key).begins_with("file:") and bool(saved_flags[key]):
					GameState.set_flag(str(key), true)
	restore_issue = VN_SAVE.restore(saved, player)
	_path = VN_SAVE.line_file(saved) if restore_issue == "" else first.path
	_refresh_phone_button()


func _process(_delta: float) -> void:
	_game().text_speed = SETTINGS.text_speed


func _exit_tree() -> void:
	GameState.flush_read_lines()


# ---------------------------------------------------------------------------
# Which file plays
# ---------------------------------------------------------------------------
## {"path", "label"} of the first file to play; path "" when there is nothing to play.
func _first_file() -> Dictionary:
	match mode:
		"campaign":
			return _campaign_file()
		_:
			_file_index = 0
			return _chain_file()


func _campaign_file() -> Dictionary:
	var path := GameState.current_chapter()
	if path == "":
		return {"path": "", "label": ""}
	var label := ""
	if path == GameState.chapters[GameState.AFTERMATH_CHAPTER]:
		label = "mission_clear"
		if not GameState.first_shot_outcome.is_empty():
			label = "first_shot_" + GameState.first_shot_outcome
	return {"path": path, "label": label}


func _chain_file() -> Dictionary:
	if _file_index >= _files.size():
		return {"path": "", "label": ""}
	var path := _files[_file_index]
	var label := _label
	if mode == "chain" and path == GameState.chapters[GameState.AFTERMATH_CHAPTER]:
		label = "first_shot_" + _first_shot
	return {"path": path, "label": label}


func _play(next: Dictionary) -> void:
	_path = next.path
	_receipt_opened = false
	_refresh_phone_button()
	player.play_file(next.path, next.label)


func _on_player_finished(_result: Dictionary) -> void:
	_after_file.call_deferred()


## One file is done: the next one, or the end.
func _after_file() -> void:
	match mode:
		"campaign":
			VN_GAME.write_back(_game().vn_state())
			_save(GameState.advance_chapter, func() -> void:
				var next := _campaign_file()
				if next.path == "":
					_end()
				else:
					_play(next))
		"chain":
			_file_index += 1
			var next := _chain_file()
			if next.path == "":
				_end()
			else:
				_play(next)
		_:
			_end()


func _end() -> void:
	if _done:
		return
	_done = true
	var result := {"vn_state": _game().vn_state()}
	if mode != "campaign":
		result["file"] = _path
	finished.emit(result)


## Runs [action] (a GameState write); on success [then]. A failure waits for a click to retry.
func _save(action: Callable, then: Callable) -> void:
	if action.call() == OK:
		_notice.hide()
		then.call()
		return
	_notice.text = "Progress could not be saved. Click to retry."
	_notice.show()
	_retry = func() -> void: _save(action, then)


func _input(event: InputEvent) -> void:
	if _retry.is_valid() and event is InputEventMouseButton and event.pressed:
		get_viewport().set_input_as_handled()
		var again := _retry
		_retry = Callable()
		again.call()


# ---------------------------------------------------------------------------
# The engine's hooks
# ---------------------------------------------------------------------------
## "@ call <name>": the engine holds the story until resume().
func _on_call(call_name: String, _arg: String) -> void:
	match call_name:
		"phone":
			if _phone_button.visible and not _receipt_opened:
				_receipt_opened = true
				_phone_call_waiting = true
				_open_phone()
			else:
				player.resume()
		"first_shot":
			match mode:
				"campaign":
					VN_GAME.write_back(_game().vn_state())
					_save(GameState.start_first_shot, func() -> void:
						GameState.flush_read_lines()
						call_requested.emit("first_shot"))
				"chain":
					print("Debug: first shot skipped (dry run); playing on as '%s'" % _first_shot)
					_after_file.call_deferred()
				_:
					player.resume()   # one file alone: as the old player, the call is ignored
		_:
			push_warning("VN: no handler for @ call " + call_name)
			player.resume()


## "@ file <id>". Also runs on silent replays (rollback, loading), so it only sets flags;
## the toast is sent the first time the campaign sees the entry.
func _on_directive(verb: String, arg: String) -> void:
	if verb != "file":
		return
	var id := arg.strip_edges()
	if id == "":
		return
	_game().set_flag("file:" + id)
	if not GameState.has_flag("file:" + id):
		GameState.set_flag("file:" + id)
		filed.emit(id)


func _on_backlog(entry: Dictionary) -> void:
	HISTORY.record(str(entry.get("speaker", "")), str(entry.get("text", "")))


func _on_choice_added(node: Node) -> void:
	if node is Button:
		var b := node as Button
		b.pressed.connect(func() -> void: HISTORY.record("", b.text, true))


func _on_ui_hidden(hidden: bool) -> void:
	_quick.visible = not hidden
	_refresh_phone_button()


# ---------------------------------------------------------------------------
# The phone
# ---------------------------------------------------------------------------
func _build_phone() -> void:
	_phone_button = Button.new()
	_phone_button.name = "PhoneButton"
	_phone_button.text = "Phone"
	_phone_button.focus_mode = Control.FOCUS_NONE
	_phone_button.position = Vector2(868, 12)
	_phone_button.pressed.connect(_open_phone)
	add_child(_phone_button)
	_phone = CAMPAIGN_PHONE.new()
	_phone.name = "Phone"
	add_child(_phone)
	_phone.closed.connect(_phone_closed)


## The phone exists once the first shot is done (or, in a debug chain, for its aftermath).
func _refresh_phone_button() -> void:
	if not is_instance_valid(_phone_button):
		return
	var allowed := not GameState.first_shot_outcome.is_empty()
	if mode == "chain" and _path == GameState.chapters[GameState.AFTERMATH_CHAPTER]:
		allowed = true
	_phone_button.visible = allowed and not player.ui_hidden and not _phone.visible


func is_phone_open() -> bool:
	return _phone.visible


## The story stops while the phone is up: no click or key reaches the player.
func _open_phone() -> void:
	player.skip_mode = PLAYER.SKIP_OFF
	player.auto_forward = false
	player.process_mode = Node.PROCESS_MODE_DISABLED
	_phone.open()
	_refresh_phone_button()


func _phone_closed() -> void:
	player.process_mode = Node.PROCESS_MODE_INHERIT
	_refresh_phone_button()
	if _phone_call_waiting:
		_phone_call_waiting = false
		player.resume()


# ---------------------------------------------------------------------------
# The quick menu, as in Ren'Py: History, Skip, Menu
# ---------------------------------------------------------------------------
## Small buttons at the bottom of the screen. They never take keyboard focus, so Space and
## Enter keep advancing the text.
func _build_quick_menu() -> void:
	_quick = HBoxContainer.new()
	_quick.name = "QuickMenu"
	_quick.position = Vector2(350, 514)
	_quick.add_theme_constant_override("separation", 18)
	add_child(_quick)
	for item in ["History", "Skip", "Auto", "Menu"]:
		var b := Button.new()
		b.name = item
		b.text = item
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_color_override("font_color", Color(0.75, 0.77, 0.8, 0.8))
		b.add_theme_color_override("font_pressed_color", Color(1.0, 0.86, 0.45))
		_quick.add_child(b)
	_quick.get_node("History").pressed.connect(func() -> void: history_requested.emit())
	_quick.get_node("Menu").pressed.connect(func() -> void: menu_requested.emit())
	var skip: Button = _quick.get_node("Skip")
	skip.toggle_mode = true
	skip.toggled.connect(set_skip)
	var auto: Button = _quick.get_node("Auto")
	auto.toggle_mode = true
	auto.toggled.connect(set_auto)


## Skip read lines (Ren'Py's Skip). The engine turns it off by itself at a choice, an unread
## line, name entry, an "@ call" or the end. Holding Ctrl skips too (the config's skip key).
func set_skip(on: bool) -> void:
	player.skip_mode = PLAYER.SKIP_READ if on else PLAYER.SKIP_OFF


func _on_skip_changed(skip_mode: int) -> void:
	(_quick.get_node("Skip") as Button).set_pressed_no_signal(skip_mode != PLAYER.SKIP_OFF)


## Auto-forward (Ren'Py's Auto): each line moves on by itself a moment after it has typed out.
## The engine turns it off at a choice, name entry, an "@ call", the end and a rollback.
func set_auto(on: bool) -> void:
	player.auto_forward = on


func _on_auto_changed(on: bool) -> void:
	(_quick.get_node("Auto") as Button).set_pressed_no_signal(on)
