extends Node
## Run with --headless --path game res://tests/vn_engine_parity.tscn.  Ticket 017.
##
## Every scene file is read by both players, the old one (story/vn.gd) and the shared engine
## (vn_engine/vn.gd), and the lines must agree: kind, speaker and words of every dialogue
## and narration line and every choice, in order; the "@ stage" directions, in order; and every label
## must land on the same beat. The engine side is read only through its public API
## (scan_translatable, play_file, label_beat).

const FORK := preload("res://story/vn.gd")
const PLAYER_SCENE := preload("res://vn_engine/vn.tscn")
const DIRS := ["res://story/scenes/", "res://story/scenes/placeholder/"]

var _failures := 0


func _ready() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> bool:
	if not ok:
		_failures += 1
		push_error(what)
	return ok


func _run() -> void:
	var engine: Control = PLAYER_SCENE.instantiate()
	var files := _scene_files()
	_check(files.size() >= 7, "found the scene files (%d)" % files.size())
	engine.play_file(files[0])
	add_child(engine)
	for path in files:
		var text := FileAccess.get_file_as_string(path)
		var fork: Control = FORK.new()
		fork._parse(text)
		var nodes: Dictionary = fork._nodes
		var mine := _fork_lines(nodes)
		var theirs := _engine_lines(engine.scan_translatable(text))
		# Stage directions are compared as their own list: one after a file's last line
		# belongs to that line in both players, but the engine lists it after it.
		var my_stage := mine.filter(func(l: Array) -> bool: return l[0] == "stage")
		var their_stage := theirs.filter(func(l: Array) -> bool: return l[0] == "stage")
		_check(my_stage == their_stage, "%s: stage directions differ\n  old:    %s\n  engine: %s" % [path, str(my_stage), str(their_stage)])
		mine = mine.filter(func(l: Array) -> bool: return l[0] != "stage")
		theirs = theirs.filter(func(l: Array) -> bool: return l[0] != "stage")
		_check(mine.size() > 0, "%s: the old player reads lines" % path)
		var same := mine == theirs
		if not same:
			for i in maxi(mine.size(), theirs.size()):
				var a: Variant = mine[i] if i < mine.size() else "(none)"
				var b: Variant = theirs[i] if i < theirs.size() else "(none)"
				if a != b:
					_check(false, "%s: line %d differs\n  old:    %s\n  engine: %s" % [path, i, str(a), str(b)])
					break
		engine.play_file(path)
		for label in nodes.get("labels", {}):
			_check(engine.label_beat(label) == str(nodes.labels[label]),
				"%s: label '%s' is beat %s in the old player, '%s' in the engine" % [path, label, nodes.labels[label], engine.label_beat(label)])
		print("%s: %d lines, %d labels%s" % [path.get_file(), mine.size(), nodes.get("labels", {}).size(), "" if same else "  DIFFERENT"])
		fork.free()
	print("VN engine parity test: %d failure(s)" % _failures)
	get_tree().quit(int(_failures > 0))


func _scene_files() -> Array[String]:
	var out: Array[String] = []
	for dir in DIRS:
		var names := DirAccess.get_files_at(dir)
		names.sort()
		for f in names:
			if f.ends_with(".txt") and not f.begins_with("_"):
				out.append(dir + f)
	return out


## [kind, speaker, words] in file order from the old player's parsed beats.
func _fork_lines(nodes: Dictionary) -> Array:
	var out := []
	var beats: Dictionary = nodes.get("nodes", {})
	for i in beats.size():
		var b: Dictionary = beats[str(i)]
		for d in b.get("staging", []):
			var parts := str(d).split(" ", true, 1)
			if parts.size() == 2 and parts[0] == "stage":
				out.append(["stage", "", str(parts[1]).strip_edges()])
		if bool(b.narration):
			for line in str(b.text).split("\n"):
				out.append(["narration", "", line])
		else:
			out.append(["dialogue", str(b.speaker), str(b.text)])
		for c in b.get("choices", []):
			out.append(["choice", "", str(c.text)])
	return out


func _engine_lines(entries: Array) -> Array:
	var out := []
	for e in entries:
		var kind := str(e.get("kind", ""))
		if kind not in ["dialogue", "narration", "choice", "stage"]:
			continue
		out.append([kind, str(e.get("speaker", "")) if kind == "dialogue" else "", str(e.get("text", ""))])
	return out
