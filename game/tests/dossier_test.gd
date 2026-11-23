extends Node
## Run with --headless --path game res://tests/dossier_test.tscn.  Spec: docs/dossier_spec.md §7, §11.
## Touches GameState.flags in memory only; nothing here saves.

const DATA := preload("res://dossier/dossier_data.gd")
const DOSSIER_SCENE := preload("res://dossier/dossier.tscn")
const VN_SCENE := preload("res://story/vn_segment.tscn")
const SCENE_FILE := "res://tests/dossier_test_scene.txt"

var _failures := 0


func _ready() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> bool:
	if not ok:
		_failures += 1
		push_error(what)
	return ok


func _run() -> void:
	GameState.flags = {}
	DATA.reload()

	# --- data ---------------------------------------------------------------
	var problems := DATA.validate()
	_check(problems.is_empty(), "validate: %s" % str(problems))
	var repo := ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
	var bad_sources := DATA.validate_sources(repo)
	_check(bad_sources.is_empty(), "sources: %s" % str(bad_sources))
	_check(DATA.all().size() >= 3, "sample entries load")
	for w in DATA.warnings():
		print("warning: ", w)

	# --- the screen: new, seen, reveal --------------------------------------
	var d: CanvasLayer = DOSSIER_SCENE.instantiate()
	add_child(d)
	var a := "placeholder_person"
	var b := "placeholder_unit"
	_check(d.list_ids("new").is_empty(), "nothing filed: New is empty")
	GameState.set_flag("file:" + a)
	_check(d.list_ids("new") == [a], "a filed entry is listed in New")
	_check(d.list_ids("people") == [a] and d.list_ids("military").is_empty(), "tabs list their own category")
	_check(DATA.new_count() == 1, "new count is 1")
	d.open(a)
	_check(d.is_open() and get_tree().paused, "open() shows the files and pauses the tree")
	_check(GameState.has_flag("seen:" + a), "opening an entry sets seen:<id>")
	_check(d.list_ids("new").is_empty() and DATA.new_count() == 0, "a read entry is no longer new")
	_check(d.body_bbcode().contains("[glitch]xxxxxxxx[/glitch]"), "before-reveal text shows the glitched span")
	_check(not d.body_bbcode().contains("[url=" + b), "a link to an unfiled entry is not clickable")
	_check(d.body_bbcode().contains("Placeholder Unit") or d.body_bbcode().contains("a unit"), "hand link text is shown")
	d.close()
	_check(not get_tree().paused, "close() unpauses a tree it paused")

	GameState.set_flag("file:" + b)
	d.open(a)
	_check(d.body_bbcode().contains("[url=" + b + "]"), "a link to a filed entry is clickable")
	d.close()

	GameState.set_flag(d.REVEAL_FLAG)
	_check(d.list_ids("new") == [a, b] or d.list_ids("new") == [a], "the reveal makes revised files new again")
	_check(d.list_ids("new").has(a), "entry a is new again after the reveal")
	d.open(a)
	_check(d.body_bbcode().contains("(revised)"), "after the reveal the entry shows its after text")
	d._original.button_pressed = true
	_check(not d.body_bbcode().contains("(revised)"), "Original filing shows the before text")
	d.close()

	# --- glitch spans -------------------------------------------------------
	_check(DATA.mark_up("{{x|f}}").contains("[glitch]x[/glitch]"), "a glitch span renders glitched")
	GameState.set_flag("f")
	_check(DATA.mark_up("{{x|f}}") == "x", "a glitch span clears once its flag is set")
	_check(DATA.mark_up("{{x}}").contains("[glitch]"), "a flagless glitch span never clears")

	# --- story terms (§11) --------------------------------------------------
	_check(not DATA.mark_up("The Placeholder Place is quiet.").contains("[url="), "an unfiled term stays plain")
	GameState.set_flag("file:placeholder_place")
	var linked := DATA.mark_up("The Placeholder Place is quiet.")
	_check(linked.contains("[url=placeholder_place]") and linked.contains("[u]Placeholder Place[/u]"), "a filed term is underlined and linked")
	_check(not DATA.mark_up("The \\Placeholder Place is quiet.").contains("[url="), "backslash-Term stays plain")
	_check(DATA.mark_up("The \\Placeholder Place is quiet.").contains("The Placeholder Place"), "backslash-Term loses its backslash")
	_check(not DATA.mark_up("Placeholder Placed and Placeholder Places").contains("[url="), "terms match whole words only")
	_check(not DATA.mark_up("{{Placeholder Place}}").contains("[url="), "glitched text is never linked")
	_check(DATA.mark_up("*Placeholder Place*").contains("[i]"), "inline marks still run around a link")
	var own := DATA.render_body("placeholder_unit", true)
	_check(own.contains("[url=" + a + "]"), "a term inside an entry body links to a filed entry")

	# --- the VN: @ file, link, click ----------------------------------------
	var f := FileAccess.open(SCENE_FILE, FileAccess.WRITE)
	f.store_string("@ file placeholder_feed\nChip: Placeholder Feed and the Placeholder Place.\nChip: Second line.\nChip: Third line.\n")
	f.close()
	var vn: Control = VN_SCENE.instantiate()
	vn.begin({"file": SCENE_FILE})
	var filed_ids: Array[String] = []
	vn.filed.connect(func(id: String) -> void: filed_ids.append(id))
	var clicked: Array[String] = []
	vn.term_clicked.connect(func(id: String) -> void: clicked.append(id))
	vn.term_clicked.connect(d.open)
	add_child(vn)
	var p: Control = vn.player
	for i in 5:
		await get_tree().process_frame
	_check(filed_ids == ["placeholder_feed"] and GameState.has_flag("file:placeholder_feed"), "@ file sets the flag and emits filed")
	_check(p.text_label.text.contains("[url=placeholder_feed]"), "the first mention after @ file is already underlined")
	p.text_label.meta_clicked.emit("placeholder_unit")
	_check(clicked == ["placeholder_unit"] and d.is_open() and d.current == "placeholder_unit", "clicking a link opens that entry")
	d.close()
	# the click on a link itself does not advance the line: that belongs to the engine's player
	# (its own tests); here only the line that is up is checked, then that advance() moves on.
	var line_before: String = p.line_id()
	p.advance()
	p.advance()
	_check(p.line_id() != line_before, "advancing moves past the line")

	vn.queue_free()
	d.queue_free()
	DirAccess.remove_absolute(SCENE_FILE)
	GameState.flags = {}
	get_tree().paused = false
	print("Dossier test: %d failure(s)" % _failures)
	get_tree().quit(1 if _failures > 0 else 0)
