extends Node
## The game's one persistent scene. Spec: docs/main_spec.md.
##
## It asks the calendar what plays next, swaps that in through the Transition layer,
## waits for the segment's finished(result), saves, and asks again. Segments never
## change scene and never advance the day themselves.
##
## A segment is any scene whose root has:  signal finished(result: Dictionary)
## and optionally:                         func begin(args: Dictionary)  (called before it enters the tree)

signal shown(node: Node)   ## a swap has completed; the tests wait on this
signal _clicked

const CALENDAR := preload("res://calendar/calendar.gd")
const VN_SCENE := preload("res://story/vn_segment.tscn")
const VN_GAME := preload("res://autoload/vn_game.gd")
const FIRST_SHOT_SCENE := preload("res://story/first_shot/first_shot.tscn")
const HUB_SCENE := preload("res://hub/hub.tscn")
const PHONE := preload("res://ui/phone.gd")
const DOSSIER_DATA := preload("res://dossier/dossier_data.gd")
const OPENING_SEGMENT := "d01_opening"
const TITLE := preload("res://title/title.gd")

@onready var world: Node = $World
@onready var story: CanvasLayer = $Story
@onready var hud: CanvasLayer = $HUD
@onready var pause: CanvasLayer = $Pause
@onready var dossier: CanvasLayer = $Dossier   ## the files: an overlay, not a segment
@onready var transition: CanvasLayer = $Transition

var current: Node          ## the hub or the segment on screen
var current_id := ""       ## the segment in play; "" in the hub
var at_title := false      ## the title screen is up (or fading in)
## --skip-title (after "--" on the command line) goes straight to the calendar. Tests set it.
var skip_title := "--skip-title" in OS.get_cmdline_user_args()

var _notice: Label
var _phone: Control
var _phone_button: Button


func _ready() -> void:
	_notice = Label.new()
	_notice.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_notice.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_notice.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_notice.offset_bottom = -24
	_notice.hide()
	transition.add_child(_notice)
	_phone_button = Button.new()
	_phone_button.name = "PhoneButton"
	_phone_button.text = "Phone"
	_phone_button.position = Vector2(868, 12)
	_phone_button.hide()
	_phone_button.pressed.connect(func() -> void: _phone.open())
	hud.add_child(_phone_button)
	dossier.closed.connect(_dossier_closed)
	if OS.is_debug_build():
		for problem in CALENDAR.validate():
			push_error("Calendar: " + problem)
		for problem in DOSSIER_DATA.validate():
			push_error("Dossier: " + problem)
		for warning in DOSSIER_DATA.warnings():
			push_warning("Dossier: " + warning)
	if skip_title:
		_next.call_deferred()
	else:
		show_title.call_deferred()


func _input(event: InputEvent) -> void:
	if _notice.visible and event is InputEventMouseButton and event.pressed:
		_clicked.emit()


# ---------------------------------------------------------------------------
# The title screen
# ---------------------------------------------------------------------------
func show_title() -> void:
	at_title = true
	current_id = ""
	var title := TITLE.new()
	title.setup(GameState.has_checkpoint or GameState.load_error != OK)
	title.continue_requested.connect(_leave_title.bind(false))
	title.new_game_requested.connect(_leave_title.bind(true))
	title.load_requested.connect(load_restore_point)
	title.load_manual_requested.connect(load_manual)
	await _show(title, world)


func _leave_title(new_game: bool) -> void:
	if not at_title or transition.is_busy():
		return
	if new_game:
		await _save(GameState.new_campaign)
	elif GameState.load_error != OK:
		_say("The campaign save could not be loaded. New Game starts over.")
		return
	at_title = false
	await _next()


## The in-game menu's Main Menu. The save still names the segment in play, so Continue
## replays it from its start; whatever it changed in memory is thrown away.
func return_to_title() -> void:
	if at_title:
		return
	if dossier.is_open():
		dossier.close()
	get_tree().paused = false
	GameState.reload_campaign()
	await show_title()


## Load (title or in-game menu, after its confirm): the restore point becomes the campaign
## save and play resumes from it, as Continue would. What was on screen is dropped unsaved.
func load_restore_point(index: int) -> void:
	await _load_save(GameState.load_restore_point.bind(index), "That autosave could not be loaded.")


## Load a manual save (same as above, from the Saves section of the Load page).
func load_manual(number: int) -> void:
	await _load_save(GameState.load_manual.bind(number), "That save could not be loaded.")


func _load_save(load_it: Callable, failure: String) -> void:
	if transition.is_busy():
		return
	if dossier.is_open():
		dossier.close()
	get_tree().paused = false
	if load_it.call() != OK:
		_say(failure)
		return
	_say("")
	at_title = false
	current_id = ""
	await _next()


## True when the segment on screen is a VN on a line that a manual save can capture.
func can_capture_vn_line() -> bool:
	return current_id != "" and not current_id.begins_with("debug:") \
		and is_instance_valid(current) and current.has_method("can_capture_line") \
		and current.can_capture_line()


## The in-game menu's Save: copies the campaign save into manual slot `number`, attaching
## the exact VN line on screen when in a scene (ticket 019). Refused while the transition is busy.
func save_manual(number: int) -> Error:
	if transition.is_busy():
		return ERR_BUSY
	var info := {}
	if current_id != "":
		info = CALENDAR.restore_info(CALENDAR.segment(current_id), GameState.day)
	var line := {}
	if can_capture_vn_line():
		line = current.capture_line()
	var error := GameState.save_manual(number, info, line)
	if error != OK:
		push_warning("Manual save not written: %s" % error_string(error))
	return error


## A restore point copies the save just written: before a marked segment (from _start) or
## at the start of every CHECKPOINT_EVERY-th day (from _complete). A failed write never
## stops the game.
func _make_restore_point(reason: String, seg: Dictionary) -> void:
	var error := GameState.make_restore_point(reason, CALENDAR.restore_info(seg, GameState.day))
	if error != OK:
		push_warning("Restore point (%s) not written: %s" % [reason, error_string(error)])


# ---------------------------------------------------------------------------
# The loop: calendar -> segment -> calendar
# ---------------------------------------------------------------------------
func _next() -> void:
	if GameState.load_error != OK:
		_say("The campaign save could not be loaded.")
		return
	var step := CALENDAR.next_step()
	match step.kind:
		"segment":
			await _start(step.id)
		"hub":
			await _open_hub()
		"end":
			await _show(_end_card(), world)


func _open_hub() -> void:
	current_id = ""
	var hub := HUB_SCENE.instantiate()
	hub.setup(CALENDAR.offers())
	hub.segment_chosen.connect(_start, CONNECT_ONE_SHOT)
	hub.menu_requested.connect(pause.open)
	hub.dossiers_requested.connect(dossier.open)
	await _show(hub, world)


## The hub's Dossiers label shows the unread count, which the files just changed.
func _dossier_closed() -> void:
	if is_instance_valid(current) and current.has_method("refresh_dossier_count"):
		current.refresh_dossier_count()


func _start(id: String) -> void:
	if GameState.debug_first_shot and id == GameState.OPENER_SEGMENT:
		await _complete(id, {})
		return
	var seg := CALENDAR.segment(id)
	var mark := CALENDAR.restore_mark(seg)
	var fresh_start := GameState.active_segment != id
	await _save(func() -> Error: return GameState.begin_segment(id))
	if mark != "" and fresh_start:
		_make_restore_point(mark, seg)
	current_id = id
	match str(seg.get("type", "")):
		"skip":
			await _complete(id, {})
		"vn":
			if id == OPENING_SEGMENT and _first_shot_due():
				await _show_first_shot()
			else:
				await _show_vn(str(seg.get("source", "")))
		"minigame":
			var node: Node = load(seg.source).instantiate()
			if node.has_method("begin"):
				node.begin(seg.get("args", {}))
			node.finished.connect(func(result: Dictionary) -> void: _complete(id, result), CONNECT_ONE_SHOT)
			await _show(node, world)


func _complete(id: String, result: Dictionary) -> void:
	var outputs := CALENDAR.outputs_for(id, result)
	var used := CALENDAR.slots_used(id)
	var day_before := GameState.day
	await _save(func() -> Error: return GameState.complete_segment(id, outputs, used))
	current_id = ""
	if GameState.day != day_before and CALENDAR.is_checkpoint(GameState.day):
		var fixed := CALENDAR.scripted_pending()
		_make_restore_point("checkpoint", CALENDAR.segment(fixed) if fixed != "" else {})
	await _next()


# ---------------------------------------------------------------------------
# The Day 1 opening: the VN walks GameState.chapters and calls the first shot
# (every scene plays through the engine wrapper, story/vn_segment.tscn)
# ---------------------------------------------------------------------------
func _show_vn(file: String) -> void:
	var vn := VN_SCENE.instantiate()
	var args := {"file": file}
	if not GameState.vn_line.is_empty():
		args["vn_line"] = GameState.vn_line
	vn.begin(args)
	var id := current_id
	vn.finished.connect(func(result: Dictionary) -> void:
		# The engine's copy of stats, flags and name goes to GameState here, then the one save.
		VN_GAME.write_back(result.get("vn_state", {}))
		_complete(id, result), CONNECT_ONE_SHOT)
	vn.filed.connect(dossier.notify_filed)
	vn.term_clicked.connect(dossier.open)
	vn.history_requested.connect(pause.open_history)
	vn.menu_requested.connect(pause.open)
	vn.call_requested.connect(func(call_name: String) -> void:
		if call_name == "first_shot":
			_show_first_shot())
	await _show(vn, story)


func _show_first_shot() -> void:
	var shot := FIRST_SHOT_SCENE.instantiate()
	shot.finished.connect(func(_result: Dictionary) -> void: _show_vn(""), CONNECT_ONE_SHOT)
	await _show(shot, world)


func _first_shot_due() -> bool:
	return GameState.first_shot_pending or (GameState.debug_first_shot and GameState.first_shot_outcome.is_empty())


# ---------------------------------------------------------------------------
# Swapping and saving
# ---------------------------------------------------------------------------
func _show(node: Node, parent: Node) -> void:
	await transition.swap(func() -> void:
		if is_instance_valid(current):
			current.get_parent().remove_child(current)
			current.queue_free()
		current = node
		_refresh_phone(parent == world and current_id == "" and not at_title)
		parent.add_child(node))
	shown.emit(node)


## The phone is the only instrument on the HUD layer, and only the hub shows it.
## (The VN carries its own.) It is rebuilt each time so its day reads true.
func _refresh_phone(in_hub: bool) -> void:
	if is_instance_valid(_phone):
		_phone.queue_free()
	_phone = PHONE.new()
	hud.add_child(_phone)
	_phone_button.visible = in_hub and not GameState.first_shot_outcome.is_empty()


func _save(action: Callable) -> void:
	while action.call() != OK:
		_say("Progress could not be saved. Click to retry.")
		await _clicked
	_say("")


func _say(text: String) -> void:
	_notice.text = text
	_notice.visible = text != ""


func _end_card() -> Control:
	var card := Label.new()
	card.name = "EndCard"
	card.text = "The calendar has run out.\n(Ending placeholder.)"
	card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return card


# ---------------------------------------------------------------------------
# Called by the Debug layer
# ---------------------------------------------------------------------------
func debug_skip() -> void:
	if current_id != "" and not current_id.begins_with("debug:") and not transition.is_busy():
		_complete(current_id, {})


## Plays Tunnel Escape from chamber 0, outside the calendar: nothing is saved, no slot is
## used and no outputs are paid. Only from the hub. When it finishes, Main asks the calendar
## again, which (the slot being untouched) shows the hub.
func debug_tunnel() -> void:
	if current_id != "" or transition.is_busy() or at_title:
		return
	current_id = "debug:tunnel"
	var node: Node = load("res://minigames/tunnel/tunnel_segment.tscn").instantiate()
	node.begin({"start": "chamber_0", "ending": "none"})
	node.finished.connect(func(result: Dictionary) -> void:
		print("Debug: tunnel finished ", result)
		current_id = ""
		_next(), CONNECT_ONE_SHOT)
	await _show(node, world)


## Plays a selected runner stage outside the calendar, with no save or payout.
func debug_runner(zone: String, seed: int, start_t: float) -> void:
	if not OS.is_debug_build() or current_id != "" or transition.is_busy():
		return
	if not is_instance_valid(current) or current.scene_file_path != HUB_SCENE.resource_path:
		return
	current_id = "debug:runner"
	var node: Node = load("res://minigames/runner/runner_segment.tscn").instantiate()
	var args := {"zone": zone, "start_t": clampf(start_t, 0.0, 1.0), "debug_run": true}
	if seed != 0:
		args["seed"] = seed
	node.begin(args)
	node.finished.connect(func(result: Dictionary) -> void:
		print("Debug: runner finished ", result)
		current_id = ""
		_next(), CONNECT_ONE_SHOT)
	await _show(node, world)


## Plays scene files through the shared VN engine's wrapper (story/vn_segment.tscn,
## ticket 017). A dry run, from the
## hub only: nothing is saved (when it ends, the in-memory campaign is read back from the save,
## as Main Menu does), no slot is used. "@ call first_shot" skips the minigame and plays on
## from 04's [first_shot] label ("capture" or "miss").
func debug_vn(files: Array, first_shot: String) -> void:
	if not OS.is_debug_build() or current_id != "" or transition.is_busy() or at_title or files.is_empty():
		return
	if not is_instance_valid(current) or current.scene_file_path != HUB_SCENE.resource_path:
		return
	current_id = "debug:vn"
	var node: Node = load("res://story/vn_segment.tscn").instantiate()
	node.begin({"files": files, "first_shot": first_shot, "dry_run": true})
	node.filed.connect(dossier.notify_filed)
	node.term_clicked.connect(dossier.open)
	node.history_requested.connect(pause.open_history)
	node.menu_requested.connect(pause.open)
	node.finished.connect(func(result: Dictionary) -> void:
		print("Debug: engine VN finished ", result)
		GameState.reload_campaign()
		current_id = ""
		_next(), CONNECT_ONE_SHOT)
	await _show(node, story)


func debug_toggle_bend() -> void:
	if not OS.is_debug_build() or transition.is_busy() or not is_instance_valid(current):
		return
	if current.scene_file_path == "res://minigames/runner/runner_segment.tscn":
		var run = current.get("_run")
		if is_instance_valid(run):
			run.debug_toggle_bend()


func debug_jump(day: int) -> void:
	if transition.is_busy() or at_title:
		return
	await _save(func() -> Error: return GameState.jump_to_day(day))
	current_id = ""
	_next()


func debug_toggle_flag(flag: String) -> void:
	if flag == "" or transition.is_busy():
		return
	GameState.set_flag(flag, not GameState.has_flag(flag))
	await _save(GameState.save_campaign)
	if current_id == "" and not at_title:
		_next()


## Files every dossier entry, as if the story had shown them all.
func debug_file_all() -> void:
	for id in DOSSIER_DATA.all():
		GameState.set_flag("file:" + id)
	_debug_dossier_changed("Filed all %d entries" % DOSSIER_DATA.all().size())


## Flips the entries between their before and after versions. Turning it off also
## clears the "already revised" mark, so turning it on again replays the reveal.
func debug_toggle_reveal() -> void:
	var on := not DOSSIER_DATA.revealed()
	GameState.set_flag(DOSSIER_DATA.REVEAL_FLAG, on)
	if not on:
		GameState.set_flag(DOSSIER_DATA.REVISED_FLAG, false)
	_debug_dossier_changed("Visor reveal " + ("on" if on else "off"))


## Saves only between segments: mid-VN the flags ride along with the next commit (spec §3).
func _debug_dossier_changed(what: String) -> void:
	print("Debug: ", what)
	if dossier.is_open():
		dossier.close()
	if current_id == "" and not transition.is_busy():
		await _save(GameState.save_campaign)
		_dossier_closed()
