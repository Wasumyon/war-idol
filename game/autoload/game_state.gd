extends Node
## Shared game state, autoloaded as `GameState`.
##
const FIRST_SHOT_CHAPTER := 3
const AFTERMATH_CHAPTER := 4
const STARTING_RIG_DEBT := 600
const FIRST_INSTALLMENT := 40
const CAPTURE_RECEIPT := {"followers": 120, "cash": 180}
const MISS_RECEIPT := {"followers": 15, "cash": 60}
const SAVE_VERSION := 3
const SLOTS_PER_DAY := 2
## The cold open. A version 1 save was only ever written after it.
const OPENER_SEGMENT := "d01_opener"
const SETTINGS := preload("res://ui/settings.gd")

var _save_path := "user://campaign.save"
## Every VN line ever shown, shared by all saves (ticket 008 step 6). Keys are md5 hashes of
## "scene file + speaker + text", so editing a line makes only that line unread again.
var _read_path := "user://read_lines.save"
var _read := {}
var _read_dirty := false
## Restore points (ticket 008 step 7): rotating copies of the campaign save, made at the
## start of every 5th day and before segments the calendar marks. File N is
## <base>.restore_N.save, the base being the campaign save's path without ".save" (so the
## debug first-shot save keeps its own set) unless a test run sets a scratch one.
const RESTORE_VERSION := 1
const RESTORE_SLOTS := 6   ## files on disk at most; the setting picks how many are kept
var _restore_base := ""
var has_checkpoint := false
var load_error := OK
var debug_first_shot := false
## The state a new game starts from, taken at launch before the save is read.
var _fresh := {}

var stats := {
	"hype": 0,
	"sympathy": 0,
	"bloodlust": 0,
	"drama": 0,
	"patriotism": 0,
}
var followers := 0
var money := 0
var day := 1
## Calendar position. `slot` is 0 (day) or 1 (evening). `active_segment` is the
## segment in play, so a relaunch resumes it. `done_segments` counts completions.
var slot := 0
var active_segment := ""
## The engine's VNSave.capture() of the line on screen when saved mid-scene, or {}.
var vn_line := {}
var done_segments := {}
var flags := {}
var rig_debt := STARTING_RIG_DEBT
var first_shot_pending := false
var first_shot_outcome := ""
var first_shot_receipt := {}
var first_installment_paid := false

## The player character's name. Empty until the player enters it.
## Until then, Chip's nickname "Blockhead" is used.
var player_name := ""

## Lane geometry - the single source of truth for movement AND spawning.
var lane_count := 5
var lane_width := 4.0


func lane_x(index: int) -> float:
	return (index - (lane_count - 1) / 2.0) * lane_width


func display_name() -> String:
	var n := player_name.strip_edges()
	return n if n != "" else "Blockhead"


func set_player_name(raw: String) -> void:
	var n := raw.strip_edges()
	player_name = n if n != "" else "Phoroneus"

## Story order. The VN walks these; add scenes here as you write them.
var chapters: Array[String] = [
	"res://story/scenes/00_prologue.txt",
	"res://story/scenes/01_intro.txt",
	"res://story/scenes/02_stream.txt",
	"res://story/scenes/03_car.txt",
	"res://story/scenes/04_mission_clear.txt",
]
var chapter_index := 0


func current_chapter() -> String:
	if chapter_index >= 0 and chapter_index < chapters.size():
		return chapters[chapter_index]
	return ""


func _ready() -> void:
	_fresh = _snapshot()
	get_tree().node_added.connect(_route_sound)
	SETTINGS.load_and_apply()
	# A headless test run must not mark Wasu's own lines read: tests get a scratch file.
	if Array(OS.get_cmdline_args()).any(func(a: String) -> bool: return a.begins_with("res://tests/")):
		_read_path = OS.get_temp_dir().path_join("war-idol-read-lines-test-%d.save" % OS.get_process_id())
		_restore_base = OS.get_temp_dir().path_join("war-idol-restore-test-%d" % OS.get_process_id())
	else:
		_load_read_lines()
	var args := OS.get_cmdline_user_args()
	var fresh_debug := OS.is_debug_build() and "--debug-first-shot-fresh" in args
	debug_first_shot = fresh_debug or (OS.is_debug_build() and "--debug-first-shot" in args)
	if debug_first_shot:
		_save_path = "user://debug-first-shot.save"
	if not fresh_debug:
		load_error = load_campaign()
	if load_error == OK and debug_first_shot and not has_checkpoint:
		chapter_index = FIRST_SHOT_CHAPTER


## Every sound plays on the SFX bus unless its own code picks another: the VN's music player
## and the tunnel's music pick Music (game/default_bus_layout.tres: Master -> Music, SFX).
## Runs as each node enters the tree, before its _ready, so a later pick still wins.
func _route_sound(node: Node) -> void:
	if node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D:
		if node.bus == &"Master":
			node.bus = &"SFX"


func mark_read(key: String) -> void:
	var h := key.md5_text()
	if not _read.has(h):
		_read[h] = true
		_read_dirty = true


func is_read(key: String) -> bool:
	return _read.has(key.md5_text())


## Written when a VN leaves the screen and at quit, not on every click.
func flush_read_lines() -> Error:
	if not _read_dirty:
		return OK
	var temporary := _read_path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_var(_read)
	file.close()
	var error := DirAccess.rename_absolute(temporary, _read_path)
	if error == OK:
		_read_dirty = false
	return error


func _load_read_lines() -> void:
	if not FileAccess.file_exists(_read_path):
		return
	var file := FileAccess.open(_read_path, FileAccess.READ)
	if file == null:
		return
	var data: Variant = file.get_var()
	if data is Dictionary:
		_read = data


func _exit_tree() -> void:
	flush_read_lines()
	if _read_path.contains("read-lines-test-"):
		DirAccess.remove_absolute(_read_path)
	if _restore_base.contains("restore-test-"):
		clear_restore_points()
		clear_manual_saves()


func advance_chapter() -> Error:
	if chapter_index >= chapters.size():
		return OK
	if chapter_index == FIRST_SHOT_CHAPTER and first_shot_outcome.is_empty():
		return ERR_UNAVAILABLE
	var state := _snapshot()
	state.chapter_index = chapter_index + 1
	state.vn_line = {}
	return _commit(state)


func start_first_shot() -> Error:
	if chapter_index != FIRST_SHOT_CHAPTER or not first_shot_outcome.is_empty():
		return ERR_UNAVAILABLE
	if first_shot_pending:
		return OK
	var state := _snapshot()
	state.first_shot_pending = true
	state.vn_line = {}
	return _commit(state)


func record_first_shot(captured: bool) -> Error:
	if not first_shot_outcome.is_empty():
		return OK
	if chapter_index != FIRST_SHOT_CHAPTER:
		return ERR_UNAVAILABLE
	var state := _snapshot()
	var receipt := CAPTURE_RECEIPT if captured else MISS_RECEIPT
	state.first_shot_pending = false
	state.first_shot_outcome = "capture" if captured else "miss"
	state.first_shot_receipt = receipt.duplicate()
	state.followers = followers + int(receipt.followers)
	state.money = money + int(receipt.cash)
	state.chapter_index = AFTERMATH_CHAPTER
	state.vn_line = {}
	return _commit(state)


func repay_first_installment() -> Error:
	if first_installment_paid:
		return ERR_ALREADY_EXISTS
	if first_shot_outcome.is_empty() or money < FIRST_INSTALLMENT or rig_debt < FIRST_INSTALLMENT:
		return ERR_UNAVAILABLE
	var state := _snapshot()
	state.money = money - FIRST_INSTALLMENT
	state.rig_debt = rig_debt - FIRST_INSTALLMENT
	state.first_installment_paid = true
	return _commit(state)


## New Game: the fresh state, written over the old campaign (a broken one included).
func new_campaign() -> Error:
	load_error = OK
	return _commit(_fresh.duplicate(true))


## Forgets what is in memory and reads the save again. Main Menu does this, so the
## effects of a half-played scene never reach the save; Continue replays that scene.
func reload_campaign() -> void:
	_restore(_fresh.duplicate(true))
	has_checkpoint = false
	load_error = load_campaign()


func begin_segment(id: String) -> Error:
	if active_segment == id:
		return OK
	var state := _snapshot()
	state.active_segment = id
	state.vn_line = {}
	return _commit(state)


## Applies a segment's outputs and moves the calendar on, in one write.
## `outputs`: {"flags": {name: bool}, "stats": {name: delta}, "followers": n, "money": n}.
func complete_segment(id: String, outputs: Dictionary, slots_used: int) -> Error:
	var state := _snapshot()
	state.active_segment = ""
	state.vn_line = {}
	state.done_segments[id] = int(state.done_segments.get(id, 0)) + 1
	for key in outputs.get("flags", {}):
		state.flags[key] = bool(outputs.flags[key])
	for key in outputs.get("stats", {}):
		state.stats[key] = int(state.stats.get(key, 0)) + int(outputs.stats[key])
	state.followers = followers + int(outputs.get("followers", 0))
	state.money = money + int(outputs.get("money", 0))
	state.slot = slot + slots_used
	if state.slot >= SLOTS_PER_DAY:
		state.day = day + 1
		state.slot = 0
	return _commit(state)


func jump_to_day(target: int) -> Error:
	var state := _snapshot()
	state.day = maxi(1, target)
	state.slot = 0
	state.active_segment = ""
	state.vn_line = {}
	return _commit(state)


func segment_done(id: String) -> bool:
	return int(done_segments.get(id, 0)) > 0


func save_campaign() -> Error:
	return _commit(_snapshot())


func load_campaign() -> Error:
	if not FileAccess.file_exists(_save_path):
		return OK
	var file := FileAccess.open(_save_path, FileAccess.READ)
	if file == null:
		return FileAccess.get_open_error()
	var state := _checked(file.get_var())
	if state.is_empty():
		return ERR_FILE_CORRUPT
	_restore(state)
	has_checkpoint = true
	return OK


## A saved state brought up to SAVE_VERSION, or {} if it is not one this version can use.
func _checked(state: Variant) -> Dictionary:
	if not state is Dictionary:
		return {}
	if state.get("version") == 1:
		state.version = 2
		state.slot = 0
		state.active_segment = ""
		state.done_segments = {OPENER_SEGMENT: 1}
	if state.get("version") == 2:
		state.version = 3
		state.vn_line = {}
	if state.get("version") != SAVE_VERSION:
		return {}
	var expected := _snapshot()
	for key in expected:
		if not state.has(key) or typeof(state[key]) != typeof(expected[key]):
			return {}
	return state


# ---------------------------------------------------------------------------
# Restore points
# ---------------------------------------------------------------------------
func _restore_file(index: int) -> String:
	var base := _restore_base if _restore_base != "" else _save_path.trim_suffix(".save")
	return "%s.restore_%d.save" % [base, index]


## Copies the campaign as it stands now (it must be saved: call this right after a commit).
## `reason`: "checkpoint" | "big_choice" | "debt_wall" | "finale". `info`: what the calendar
## knows ("location", "wall_in"); see calendar.gd restore_info(). Keeps the newest
## SETTINGS.restore_points and deletes the rest.
func make_restore_point(reason: String, info := {}, line := {}) -> Error:
	if load_error != OK or not has_checkpoint:
		return ERR_UNAVAILABLE
	var points := restore_points()
	var serial := 1 if points.is_empty() else int(points[0].serial) + 1
	var index := _free_restore_slot(points)
	var meta := info.duplicate()
	meta.merge({
		"serial": serial,
		"reason": reason,
		"day": day,
		"slot": slot,
		"debt": rig_debt,
		"saved_at": Time.get_datetime_string_from_system(false, true),
	}, true)
	var state := _snapshot()
	if not line.is_empty():
		state.vn_line = line.duplicate(true)
	var error := _write_slot(_restore_file(index), meta, state)
	if error != OK:
		return error
	trim_restore_points()
	return OK


## Writes one save-slot file (restore point or manual save) through a temp file and a rename.
func _write_slot(path: String, meta: Dictionary, state: Dictionary) -> Error:
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var written := file.store_var({"version": RESTORE_VERSION, "meta": meta, "state": state})
	file.flush()
	var error := file.get_error()
	file.close()
	if not written or error != OK:
		DirAccess.remove_absolute(temporary)
		return ERR_FILE_CANT_WRITE
	error = DirAccess.rename_absolute(temporary, path)
	if error != OK:
		DirAccess.remove_absolute(temporary)
	return error


## A file number not in use; when all are, the oldest one's.
func _free_restore_slot(points: Array) -> int:
	var used := {}
	for point in points:
		used[point.index] = true
	for index in range(1, RESTORE_SLOTS + 1):
		if not used.has(index):
			return index
	return points[-1].index


## Every restore point on disk, newest first: its metadata plus "index" (the file number).
## Unreadable files are left out.
func restore_points() -> Array:
	var out := []
	for index in range(1, RESTORE_SLOTS + 1):
		var data := _read_restore(index)
		if not data.is_empty():
			var meta: Dictionary = data.meta.duplicate()
			meta["index"] = index
			out.append(meta)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.serial) > int(b.serial))
	return out


func _read_restore(index: int) -> Dictionary:
	return _read_slot(_restore_file(index))


## A slot file's {version, meta, state}, or {} if it is missing or unusable.
func _read_slot(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var data: Variant = file.get_var()
	if not data is Dictionary or data.get("version") != RESTORE_VERSION:
		return {}
	if not data.get("meta") is Dictionary or not data.get("state") is Dictionary:
		return {}
	if not data.meta.has("serial"):
		return {}
	return data


## Keeps the newest `keep` restore points (the setting, by default) and deletes the rest.
func trim_restore_points(keep := -1) -> void:
	if keep < 0:
		keep = SETTINGS.restore_points
	var points := restore_points()
	for i in range(keep, points.size()):
		DirAccess.remove_absolute(_restore_file(points[i].index))


func clear_restore_points() -> void:
	for index in range(1, RESTORE_SLOTS + 1):
		DirAccess.remove_absolute(_restore_file(index))
		DirAccess.remove_absolute(_restore_file(index) + ".tmp")


## Replaces the campaign save with restore point file `index` and loads it. Everything
## played since is gone; the other restore points stay. A broken campaign save is replaced too.
func load_restore_point(index: int) -> Error:
	return _load_slot_data(_read_restore(index))


## Manual saves (ticket 013; mid-scene VN line added in ticket 019): MANUAL_SLOTS numbered
## files beside the restore points (<base>.manual_N.save), same format, never rotated or
## trimmed. A manual save copies the campaign save on disk and attaches `line` (the engine's
## VNSave.capture() when made mid-scene, or {} at the hub / in a minigame).
const MANUAL_SLOTS := 6


func _manual_file(number: int) -> String:
	var base := _restore_base if _restore_base != "" else _save_path.trim_suffix(".save")
	return "%s.manual_%d.save" % [base, number]


## Saves the campaign into manual slot `number` (1 to MANUAL_SLOTS), replacing what was there.
## `info`: what the calendar knows about the segment in play ("location", "wall_in").
## `line`: the engine's VNSave.capture() when saving mid-scene, or {}.
func save_manual(number: int, info := {}, line := {}) -> Error:
	if number < 1 or number > MANUAL_SLOTS:
		return ERR_PARAMETER_RANGE_ERROR
	if load_error != OK or not has_checkpoint:
		return ERR_UNAVAILABLE
	var file := FileAccess.open(_save_path, FileAccess.READ)
	if file == null:
		return FileAccess.get_open_error()
	var state := _checked(file.get_var())
	file.close()
	if state.is_empty():
		return ERR_FILE_CORRUPT
	state.vn_line = line.duplicate(true)
	var meta := info.duplicate()
	meta.merge({
		"serial": int(Time.get_unix_time_from_system()),
		"reason": "manual",
		"day": state.day,
		"slot": state.slot,
		"debt": state.rig_debt,
		"saved_at": Time.get_datetime_string_from_system(false, true),
	}, true)
	return _write_slot(_manual_file(number), meta, state)


## One entry per manual slot, in order: its metadata plus "index" (the slot number), or
## {} for an empty slot.
func manual_saves() -> Array:
	var out := []
	for number in range(1, MANUAL_SLOTS + 1):
		var data := _read_slot(_manual_file(number))
		if data.is_empty():
			out.append({})
		else:
			var meta: Dictionary = data.meta.duplicate()
			meta["index"] = number
			out.append(meta)
	return out


func clear_manual_saves() -> void:
	for number in range(1, MANUAL_SLOTS + 1):
		DirAccess.remove_absolute(_manual_file(number))
		DirAccess.remove_absolute(_manual_file(number) + ".tmp")


## Replaces the campaign save with manual slot `number`; every other save stays.
func load_manual(number: int) -> Error:
	if number < 1 or number > MANUAL_SLOTS:
		return ERR_FILE_NOT_FOUND
	return _load_slot_data(_read_slot(_manual_file(number)))


func _load_slot_data(data: Dictionary) -> Error:
	if data.is_empty():
		return ERR_FILE_NOT_FOUND
	var state := _checked(data.state.duplicate(true))
	if state.is_empty():
		return ERR_FILE_CORRUPT
	var previous := load_error
	load_error = OK
	var error := _commit(state)
	if error != OK:
		load_error = previous
	return error


func _snapshot() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"chapter_index": chapter_index,
		"day": day,
		"slot": slot,
		"active_segment": active_segment,
		"vn_line": vn_line.duplicate(true),
		"done_segments": done_segments.duplicate(),
		"player_name": player_name,
		"stats": stats.duplicate(),
		"flags": flags.duplicate(),
		"followers": followers,
		"money": money,
		"rig_debt": rig_debt,
		"first_shot_pending": first_shot_pending,
		"first_shot_outcome": first_shot_outcome,
		"first_shot_receipt": first_shot_receipt.duplicate(),
		"first_installment_paid": first_installment_paid,
	}


func _restore(state: Dictionary) -> void:
	chapter_index = state.chapter_index
	day = state.day
	slot = state.slot
	active_segment = state.active_segment
	vn_line = state.vn_line.duplicate(true)
	done_segments = state.done_segments
	player_name = state.player_name
	stats = state.stats
	flags = state.flags
	followers = state.followers
	money = state.money
	rig_debt = state.rig_debt
	first_shot_pending = state.first_shot_pending
	first_shot_outcome = state.first_shot_outcome
	first_shot_receipt = state.first_shot_receipt
	first_installment_paid = state.first_installment_paid


func _commit(state: Dictionary) -> Error:
	if load_error != OK:
		return load_error
	# Write the checkpoint, balances and receipt together before publishing them.
	var temporary := _save_path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var written := file.store_var(state)
	file.flush()
	var error := file.get_error()
	file.close()
	if not written or error != OK:
		return ERR_FILE_CANT_WRITE
	error = DirAccess.rename_absolute(temporary, _save_path)
	if error != OK:
		return error
	_restore(state)
	has_checkpoint = true
	return OK


func add_stat(key: String, amount: int) -> void:
	stats[key] = int(stats.get(key, 0)) + amount


func get_stat(key: String) -> int:
	return int(stats.get(key, 0))


func set_flag(key: String, value: bool = true) -> void:
	flags[key] = value


func has_flag(key: String) -> bool:
	return bool(flags.get(key, false))


func debug_line() -> String:
	return "day %d slot %d | followers %d | money %d | stats %s | flags %s" % [
		day, slot, followers, money, str(stats), str(flags)
	]
