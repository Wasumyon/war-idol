extends Control
## Kinetic-VN driver. Reads a plain-text script - no JSON, no build step.
##
## LINE TYPES
##   Name: text      dialogue  -> bottom box, name label, typewriter
##   text            narration -> full screen, no name, one line added per click
##   ? choice text   a branch under the line above
##   + stat n        effect for the branch/line above (e.g. + hype 5)
##   -> label        jump to a label; blank ends the scene
##   == label        a named beat to jump to
##   # comment       ignored
##
## DIRECTIVES - two kinds:
##
##   MODE (STICKY) - sets a state that lasts until changed. Add "off" to undo.
##     @ fullscreen / @ fullscreen off
##     @ box                     (shorthand for @ fullscreen off)
##     @ center / @ center off
##     @ right  / @ right off
##     @ small  / @ small off
##     @ large  / @ large off
##     @ narration / @ narration off   (alias of @ fullscreen: line-by-line
##                                      prose, no text box, no name)
##
##   EVENT (ONE-SHOT) - happens on the line it is attached to, then gone.
##     @ stage <text>            stage direction -> italic line above
##     @ sfx <name>              play game/assets/sfx/<name> (one-shot)
##     @ music <name>            play game/assets/music/<name>, looping; "@ music stop"
##     @ shake                   brief shake of the text area
##     @ glitch [seconds]        brief full-screen glitch (feed failing)
##     @ auto [seconds]          play this node through by itself, then move on
##                               (default 1.2; a click still skips it)
##     @ page                    start a new page (break the narration block)
##                               "---" alone on a line means the same thing
##     @ img <name>              swap the full-screen illustration (sticky)
##                               files live in res://assets/img/<name>.png|webp|jpg
##                               "@ img none" clears it
##     @ zoom <factor>           zoom the illustration; "@ zoom 1" resets
##     @ pan <dx> <dy> [sec]     slide the illustration, px at 960x540, from the
##                               camera's side: "+y" pans UP (toward the sky),
##                               "+x" pans right. "@ pan 0 0" recentres.
##                               Clamped to the plate's overhang, so it can never
##                               show past the edge - a portrait plate pans much
##                               further than a 16:9 one (see the warning).
##     @ sat <value> [sec]       illustration saturation: 1 untouched, 0 grey,
##                               2 over-hot. "@ sat 1" resets.
##     @ fade [seconds]          fade the screen to black (default 1.5s)
##                               "@ img black" / "@ img white" set a flat colour
##                               "@ fade off" clears a fade
##     @ input_name              open the name-entry panel
##     @ call first_shot         start Chip's filming request after the line
##     @ call phone              open the stream receipt after the line
##     @ file <id>               file the dossier entry <id> (docs/dossier_spec.md §3): sets
##                               flag file:<id>, emits filed(id), toasts. Before the line shows,
##                               so the first mention of its terms is already underlined.
##
##   PRESETS - name a bundle of effects once, then reuse the name in this scene.
##     @ preset tremble = shake + zoom 1.15 + sfx shuffle
##     @ tremble                 (same as writing all three effects)
##   Presets are per-file. Define them near the top; order does not matter.
##
##   CAST - whitelist speaker names so multi-word names read as dialogue
##   ("Captain Keno: ..."), while "Our contract: 50/50" stays narration.
##   Short forms map a letter to a name:
##     @ cast Captain Keno, C=Chip, P=Player
##   (A single word before ":" is always treated as a speaker anyway.)
##
##   INLINE: ***bi*** bold-italic,  **bold**,  *italic*,  _italic_  (___ and __ too).
##   \* \_ \` \^ \,  give a LITERAL mark.  Backticks give [code].
##
## A line is dialogue ONLY if the text before the first ":" is one word.
## So "Chip: hi" is dialogue, but "Our contract: split 50/50" is narration.
##
## In narration AND dialogue:
##   blank line  = a paragraph gap (an empty line on screen)
##   "|"         = an extra click: the typewriter pauses there, but the
##                 text keeps rendering on the same line  (a|b -> "a b")
##
## "Player:" resolves to GameState.display_name() - "Blockhead" until the player
## enters a name, then that name. "{player}" in text expands the same way.

const SCRIPT_FX := preload("res://story/script_effect.gd")
const INLINE_MARKS := preload("res://story/inline_marks.gd")
const DOSSIER_DATA := preload("res://dossier/dossier_data.gd")
const GLITCH_FX := preload("res://dossier/glitch_effect.gd")
const CAMPAIGN_PHONE := preload("res://ui/phone.gd")
const SETTINGS := preload("res://ui/settings.gd")   # text_speed scales the typewriter
const HISTORY := preload("res://ui/history.gd")     # the backlog: every line shown
const CHARS_PER_SEC := 45.0
const NARR_CHARS_PER_SEC := 80.0    # narration typewriter speed (brisk; tune to taste)
const SFX_DIR := "res://assets/sfx/"
const MUSIC_DIR := "res://assets/music/"
const SFX_EXTS := ["ogg", "wav", "mp3"]
const MODE_VERBS := ["fullscreen", "narration", "box", "center", "right", "small", "large", "fast", "speed"]
const EVENT_VERBS := ["stage", "sfx", "music", "shake", "glitch", "auto", "page", "img", "image", "zoom", "pan", "sat", "saturate", "fade", "input_name", "call", "file"]
const IMG_DIR := "res://assets/img/"
const IMG_EXTS := ["png", "webp", "jpg", "jpeg"]
const BG_DEFAULT := Color(0.07, 0.07, 0.09, 1)

## Desaturates the illustration. "@ sat 0.2" is nearly monochrome, 1 is untouched,
## above 1 is over-hot - so a shot can be drained of colour and then bleed back in.
const BG_SHADER := """
shader_type canvas_item;
uniform float saturation : hint_range(0.0, 2.0) = 1.0;
void fragment() {
	vec4 col = texture(TEXTURE, UV);
	float l = dot(col.rgb, vec3(0.2126, 0.7152, 0.0722));
	col.rgb = mix(vec3(l), col.rgb, saturation);
	COLOR = col * COLOR;
}
"""

## Emitted when the script runs out. Main listens; run alone, nothing does.
signal finished(result: Dictionary)
## Emitted for "@ call first_shot" once the request is saved. Main swaps the minigame in.
signal call_requested(call_name: String)
## Emitted when "@ file <id>" newly files an entry. Main forwards it to the dossier.
signal filed(id: String)
## Emitted when the player clicks an underlined term. Main opens the dossier on it.
signal term_clicked(id: String)
## The quick menu's History (or the mouse wheel up) and Menu. Main opens the in-game menu.
signal history_requested
signal menu_requested

## Leave blank to play through GameState.chapters in order; set a path to play one file.
@export var chapter_file := ""

var _nodes := {}
var _node_id := ""
var _revealing := false
var _char_timer := 0.0
var _dlg_speed := CHARS_PER_SEC        # per-line typewriter rate (see @ fast)
var _narr_speed := NARR_CHARS_PER_SEC
var _char_count := 0
var _dlg_stops: Array[int] = []   # dialogue: visible-char count at each segment end
var _dlg_seg := 0                 # dialogue: current segment
var _narr_pos := 0.0       # narration typewriter cursor (visible chars)
var _narr_target := 0      # total chars in the current narration page
var _narr_typing := false
var _auto_delay := 0.0            # "@ auto": seconds between self-advances; 0 = off
var _auto_left := 0.0
var _narr_units: Array = []        # current block: reveal units {"t": text, "b": new-line?}
var _narr_shown := 0
var _page: Array = []              # revealed units on the narration page (same shape)
var _img_fade_tween: Tween
var _screen_fade_tween: Tween
var _cam_tween: Tween
var _sat_tween: Tween
var _zoom_factor := 1.0
var _pan := Vector2.ZERO      # camera offset in px; +x right, +y UP
var _pan_warned := false
var _phone: CAMPAIGN_PHONE
var _receipt_opened := false
var _continue_after_phone := false
var _ended := false
var _link_hover := 0               # labels with the mouse over a dossier link
var _quick: HBoxContainer          # the quick menu: History, Skip, Menu
var _path := ""                    # the scene file playing (read-line keys)
## The Skip toggle. Holding Ctrl skips too. Either way only read lines are skipped.
var skip_on := false
var _handed_off := false           # "@ call first_shot" sent: nothing more to skip here

@onready var box: ColorRect = $Box
@onready var portrait: TextureRect = $Portrait
@onready var name_label: Label = $Box/Name
@onready var text_label: RichTextLabel = $Box/Text
@onready var narration_label: RichTextLabel = $Narration
@onready var choices: VBoxContainer = $Choices
@onready var hint: Label = $Hint
@onready var name_panel: PanelContainer = $NamePanel
@onready var name_input: LineEdit = $NamePanel/VBox/NameInput
@onready var sfx_player: AudioStreamPlayer = $Sfx
@onready var music_player: AudioStreamPlayer = $Music
@onready var glitch: ColorRect = $Glitch
@onready var fade: ColorRect = $Fade
@onready var bg_image: TextureRect = $BgImage
@onready var bg_color: ColorRect = $Background
@onready var phone_button: Button = $PhoneButton


func _ready() -> void:
	music_player.bus = &"Music"
	sfx_player.bus = &"SFX"
	var bg_mat := ShaderMaterial.new()
	var bg_sh := Shader.new()
	bg_sh.code = BG_SHADER
	bg_mat.shader = bg_sh
	bg_image.material = bg_mat
	# sub / sup: two instances per label, different bbcode, opposite rise
	for lbl in [text_label, narration_label]:
		var sub_fx := SCRIPT_FX.new()
		sub_fx.bbcode = "sub"
		sub_fx.rise = 5.0
		var sup_fx := SCRIPT_FX.new()
		sup_fx.bbcode = "sup"
		sup_fx.rise = -9.0
		lbl.custom_effects = [sub_fx, sup_fx, GLITCH_FX.new()]
		# Dossier links: the label must see the mouse to report clicks (PASS lets the
		# click through to _unhandled_input, which skips it while a link is hovered).
		lbl.mouse_filter = Control.MOUSE_FILTER_PASS
		lbl.meta_underlined = false
		lbl.meta_clicked.connect(_on_term_clicked)
		lbl.meta_hover_started.connect(func(_m: Variant) -> void: _link_hover += 1)
		lbl.meta_hover_ended.connect(func(_m: Variant) -> void: _link_hover = maxi(_link_hover - 1, 0))
	name_input.text_submitted.connect(_on_name_submitted)
	$NamePanel/VBox/Confirm.pressed.connect(_confirm_name)
	_phone = CAMPAIGN_PHONE.new()
	add_child(_phone)
	_phone.closed.connect(_phone_closed)
	phone_button.pressed.connect(_open_phone)
	_build_quick_menu()
	_open_chapter()


## A row of small buttons at the bottom of the screen, as in Ren'Py's quick menu.
## They never take keyboard focus, so Space and Enter keep advancing the text.
func _build_quick_menu() -> void:
	_quick = HBoxContainer.new()
	_quick.name = "QuickMenu"
	_quick.position = Vector2(380, 514)
	_quick.add_theme_constant_override("separation", 18)
	add_child(_quick)
	for item in ["History", "Skip", "Menu"]:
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
	skip.toggled.connect(func(on: bool) -> void: skip_on = on)


func set_skip(on: bool) -> void:
	skip_on = on
	if is_instance_valid(_quick):
		(_quick.get_node("Skip") as Button).set_pressed_no_signal(on)


# ---------------------------------------------------------------------------
# Read lines and Skip
# ---------------------------------------------------------------------------
func _read_key(node: Dictionary) -> String:
	return "%s
%s
%s" % [_path, str(node.get("speaker", "")), str(node.get("text", ""))]


## A line counts as read once the player moves past it.
func _mark_read() -> void:
	if _nodes.get("nodes", {}).has(_node_id):
		GameState.mark_read(_read_key(_nodes["nodes"][_node_id]))


func _fully_shown() -> bool:
	if narration_label.visible:
		return not _narr_typing and _narr_shown >= _narr_units.size()
	return not _revealing and _dlg_seg + 1 >= _dlg_stops.size()


## One step of skipping per frame: through read lines only. The toggle turns itself off
## at a choice, at the first unread line, and at anything that waits on the player.
func _skip_step() -> void:
	if not (skip_on or Input.is_key_pressed(KEY_CTRL)) or _ended or _handed_off:
		return
	if name_panel.visible or _phone.visible:
		set_skip(false)
		return
	if not _nodes.get("nodes", {}).has(_node_id):
		return
	var node: Dictionary = _nodes["nodes"][_node_id]
	var waits: bool = not node.get("choices", []).is_empty() and _fully_shown()
	if waits or not GameState.is_read(_read_key(node)):
		set_skip(false)
		return
	_advance()


func _exit_tree() -> void:
	GameState.flush_read_lines()


## Segment contract: called by Main before the node enters the tree.
func begin(args: Dictionary) -> void:
	chapter_file = str(args.get("file", ""))


func _open_chapter() -> void:
	var in_campaign := chapter_file.is_empty()
	phone_button.visible = not GameState.first_shot_outcome.is_empty()
	var path := GameState.current_chapter() if in_campaign else chapter_file
	if path.is_empty():
		box.hide()
		portrait.hide()
		_end_story()
		return
	_path = path
	_load(path)
	var start := str(_nodes.get("start", ""))
	if path == GameState.chapters[GameState.AFTERMATH_CHAPTER]:
		var label := "mission_clear"
		if in_campaign and not GameState.first_shot_outcome.is_empty():
			label = "first_shot_" + GameState.first_shot_outcome
		start = str(_nodes.get("labels", {}).get(label, start))
	_goto(start)


func _open_phone() -> void:
	phone_button.hide()
	choices.hide()
	_phone.open()


func _phone_closed() -> void:
	phone_button.show()
	choices.show()
	if _continue_after_phone:
		_continue_after_phone = false
		_advance()
	else:
		phone_button.grab_focus()


# ---------------------------------------------------------------------------
# Parsing
# ---------------------------------------------------------------------------
func _load(path: String) -> void:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("VN: cannot open " + path)
		return
	_parse(f.get_as_text())
	_fade_reset()


func _parse(text: String) -> void:
	var blocks: Array = []
	var labels := {}
	var pending_label := ""
	var pending_staging: Array[String] = []   # EVENT directives only
	var pending_mode := false                 # did a MODE directive just appear?
	var pending_page := false                 # did "@ page" just force a page break?
	var pending_blank := false                # was there a blank line (paragraph gap)?
	var modes := {"fullscreen": false, "align": "left", "size": "normal"}
	var cur = null
	var last_choice = null

	# Presets: "@ preset name = fx + fx" defines a nickname for this scene.
	# Collected up front so order within the file does not matter.
	var presets := {}
	for raw in text.split("\n"):
		var pl: String = str(raw).strip_edges()
		if not pl.begins_with("@"):
			continue
		var pd := pl.substr(1).strip_edges()
		var pdp := pd.split(" ", true, 1)
		if str(pdp[0]) != "preset" or pdp.size() < 2:
			continue
		var spec := str(pdp[1])
		var eq := spec.find("=")
		if eq <= 0:
			continue
		var pname := spec.substr(0, eq).strip_edges()
		var fx: Array = []
		for part in spec.substr(eq + 1).split("+"):
			var t := str(part).strip_edges()
			if t != "":
				fx.append(t)
		if pname != "":
			presets[pname] = fx

	# Cast: "@ cast Name" (comma-separated OK) whitelists speaker names that may
	# contain spaces, so "Captain Keno: ..." is dialogue while
	# "Our contract: 50/50" stays narration. Collected up front; per file.
	var cast := {}
	for raw in text.split("\n"):
		var cl: String = str(raw).strip_edges()
		if not cl.begins_with("@"):
			continue
		var cdp := cl.substr(1).strip_edges().split(" ", true, 1)
		if str(cdp[0]) != "cast" or cdp.size() < 2:
			continue
		for nm in str(cdp[1]).split(","):
			var n := str(nm).strip_edges()
			if n == "":
				continue
			var eq := n.find("=")
			if eq > 0:
				var tok := n.substr(0, eq).strip_edges()
				var disp := n.substr(eq + 1).strip_edges()
				if tok != "" and disp != "":
					cast[tok.to_lower()] = disp   # shorthand -> display name
			else:
				cast[n.to_lower()] = n

	for raw in text.split("\n"):
		var line: String = raw.strip_edges()
		if line == "":
			pending_blank = true   # a blank line in the source = a gap on the page
			continue
		if line.begins_with("#"):
			continue

		# "---" alone on a line (three or more hyphens) is an alias for "@ page".
		if line.length() >= 3 and line.replace("-", "") == "":
			pending_page = true
			continue

		if line.begins_with("=="):
			pending_label = line.substr(2).strip_edges()
			last_choice = null
			continue

		if line.begins_with("@"):
			var d := line.substr(1).strip_edges()
			var dp := d.split(" ", true, 1)
			var verb := str(dp[0])
			var arg := str(dp[1]).strip_edges() if dp.size() > 1 else ""
			if verb == "page":
				pending_page = true
			elif verb == "preset" or verb == "cast":
				pass   # declarations were collected above
			elif MODE_VERBS.has(verb):
				_apply_mode(modes, verb, arg)
				pending_mode = true
			elif presets.has(verb) and not EVENT_VERBS.has(verb):
				for fx in presets[verb]:
					pending_staging.append(str(fx))
			else:
				pending_staging.append(d)
			continue

		if line.begins_with("?"):
			if cur == null:
				continue
			var ch := {"text": line.substr(1).strip_edges(), "effects": {}, "goto": "", "force_end": false}
			cur["choices"].append(ch)
			last_choice = ch
		elif line.begins_with("+"):
			if cur == null:
				continue
			var parts := line.substr(1).strip_edges().split(" ")
			if parts.size() >= 2:
				var key := parts[0]
				var amt := int(parts[1])
				var bag: Dictionary = last_choice["effects"] if last_choice != null else cur["effects"]
				bag[key] = int(bag.get(key, 0)) + amt
		elif line.begins_with("->"):
			if cur == null:
				continue
			var lbl := line.substr(2).strip_edges()
			if last_choice != null:
				last_choice["goto"] = lbl
				last_choice["force_end"] = (lbl == "")
			else:
				cur["next_label"] = lbl
				cur["force_end"] = (lbl == "")
		else:
			var spk := ""
			var body := line
			var i := line.find(":")
			if i > 0:
				var prefix := line.substr(0, i).strip_edges()
				var key := prefix.to_lower()
				if prefix != "" and cast.has(key):
					spk = str(cast[key])
					body = line.substr(i + 1).strip_edges()
				elif prefix != "" and not prefix.contains(" ") and prefix.length() <= 24:
					spk = prefix
					body = line.substr(i + 1).strip_edges()
			var is_narr: bool = spk == "" or spk == "Narrator" or spk == "~"

			# Merge consecutive narration into one block. Only a clean,
			# directive-free narration line merges, so a mode change or an
			# event starts a fresh block.
			if is_narr and pending_staging.is_empty() and not pending_mode and not pending_page and not pending_blank and not blocks.is_empty():
				var prev: Dictionary = blocks[blocks.size() - 1]
				if prev["narration"] and prev["staging"].is_empty() and prev["choices"].is_empty() and prev["next_label"] == "" and not prev["force_end"]:
					prev["text"] = str(prev["text"]) + "\n" + body
					cur = prev
					last_choice = null
					continue

			cur = {
				"label": pending_label,
				"speaker": spk,
				"text": body,
				"narration": is_narr,
				"modes": modes.duplicate(),
				"effects": {},
				"choices": [],
				"next_label": "",
				"force_end": false,
				"page_break": pending_page,
				"gap_before": pending_blank,
				"staging": pending_staging.duplicate(),
			}
			pending_label = ""
			pending_staging.clear()
			pending_mode = false
			pending_page = false
			pending_blank = false
			last_choice = null
			blocks.append(cur)

	# staging that trailed the last line (e.g. a closing "@ call").
	if not pending_staging.is_empty() and not blocks.is_empty():
		var last: Dictionary = blocks[blocks.size() - 1]
		last["staging"] = Array(last["staging"]) + Array(pending_staging)

	for i in blocks.size():
		var lbl: String = str(blocks[i]["label"])
		if lbl != "":
			labels[lbl] = i

	var nodes := {}
	for i in blocks.size():
		var b: Dictionary = blocks[i]
		var node := {
			"speaker": b["speaker"],
			"text": b["text"],
			"narration": b["narration"],
			"modes": b["modes"],
			"effects": b["effects"],
			"staging": b["staging"],
			"page_break": b["page_break"],
			"gap_before": b["gap_before"],
			"next": _resolve(str(b["next_label"]), bool(b["force_end"]), i, blocks, labels),
			"choices": [],
		}
		for c in b["choices"]:
			node["choices"].append({
				"text": c["text"],
				"effects": c["effects"],
				"goto": _resolve(str(c["goto"]), bool(c["force_end"]), i, blocks, labels),
			})
		nodes[str(i)] = node

	_nodes = {"start": "0", "nodes": nodes, "labels": labels}


func _apply_mode(modes: Dictionary, verb: String, arg: String) -> void:
	var on := arg != "off"
	match verb:
		"fullscreen", "narration":
			modes["fullscreen"] = on
		"box":
			modes["fullscreen"] = false
		"fast", "speed":
			# multiplier on the typewriter rate; "@ fast" alone is 4x
			var mult := 4.0
			if arg != "" and arg != "on":
				mult = float(arg)
			if (not on) or mult <= 0.0:
				mult = 1.0
			modes["speed"] = mult
		"center":
			if on:
				modes["align"] = "center"
			elif modes["align"] == "center":
				modes["align"] = "left"
		"right":
			if on:
				modes["align"] = "right"
			elif modes["align"] == "right":
				modes["align"] = "left"
		"small":
			modes["size"] = "small" if on else "normal"
		"large":
			modes["size"] = "large" if on else "normal"


func _resolve(label: String, force_end: bool, index: int, blocks: Array, labels: Dictionary) -> String:
	if force_end:
		return ""
	if label != "":
		if labels.has(label):
			return str(labels[label])
		push_error("VN: unknown label '%s'" % label)
		return ""
	if index + 1 < blocks.size():
		return str(index + 1)
	return ""


# ---------------------------------------------------------------------------
# Runtime
# ---------------------------------------------------------------------------
func _goto(id: String, keep_page := false) -> void:
	if id == "" or not _nodes.get("nodes", {}).has(id):
		_finish()
		return
	_node_id = id
	var node: Dictionary = _nodes["nodes"][id]
	_apply_effects(node.get("effects", {}))
	_file_entries(node)
	_handle_audio(node)
	if _has_staging(node, "shake"):
		_shake()
	if _has_staging(node, "glitch"):
		var ga := _staging_arg(node, "glitch")
		_start_glitch(float(ga) if ga != "" else 0.4)
	var iv := "img" if _has_staging(node, "img") else ("image" if _has_staging(node, "image") else "")
	if iv != "":
		_set_image(_staging_arg(node, iv))
	if _has_staging(node, "zoom"):
		var zv := _staging_arg(node, "zoom")
		_zoom(float(zv) if zv != "" else 1.1)
	if _has_staging(node, "pan"):
		_apply_pan(_staging_arg(node, "pan"))
	var sat_verb := "sat" if _has_staging(node, "sat") else ("saturate" if _has_staging(node, "saturate") else "")
	if sat_verb != "":
		_apply_sat(_staging_arg(node, sat_verb))
	if _has_staging(node, "fade"):
		var fa := _staging_arg(node, "fade")
		if fa == "off" or fa == "reset":
			_fade_reset()
		else:
			_fade_to_black(float(fa) if fa != "" else 1.5)

	# "@ auto <seconds>": play this node by itself. Re-armed on EVERY node, so a
	# timer left running by the previous one can never leak into this one.
	if _has_staging(node, "auto"):
		var aa := _staging_arg(node, "auto")
		_auto_delay = float(aa) if aa != "" else 1.2
	else:
		_auto_delay = 0.0
	_auto_left = _auto_delay

	_clear_choices()
	hint.text = ""

	var modes: Dictionary = node.get("modes", {})
	var rate := float(modes.get("speed", 1.0))
	_dlg_speed = CHARS_PER_SEC * rate
	_narr_speed = NARR_CHARS_PER_SEC * rate
	var fullscreen: bool = bool(node.get("narration", false)) or bool(modes.get("fullscreen", false))

	var body := _compose_text(node)
	if fullscreen and not bool(node.get("narration", false)):
		var spk := _speaker_name(node)
		if spk != "":
			body = "[b]%s[/b]\n%s" % [spk, body]

	if fullscreen:
		box.visible = false
		portrait.visible = false
		narration_label.visible = true
		if bool(node.get("page_break", false)):
			keep_page = false
		_narr_units = _split_units(body)
		_narr_shown = 1 if _narr_units.size() > 0 else 0
		if not keep_page:
			_page = []
		elif bool(node.get("gap_before", false)) and _page.size() > 0:
			_page.append({"t": "", "b": true})   # the source's blank line, kept as a gap
		if _narr_units.size() > 0:
			_page.append(_narr_units[0])
			HISTORY.record("", str(_narr_units[0].t))
		_render_narration(not keep_page)
		if not _narration_fits():
			_flip_page()
		_revealing = false
		_dlg_stops = []
		_dlg_seg = 0
		_present_choices()
	else:
		_page = []
		narration_label.visible = false
		box.visible = true
		portrait.visible = true
		name_label.text = _speaker_name(node)
		_setup_dialogue(body)
		HISTORY.record(name_label.text, text_label.text)

	if _has_staging(node, "input_name"):
		_show_name_input()


## Split a block body into reveal units. One source line = one click, unless
## it contains "|" pause marks - each split is another click that still
## renders on the same line.
func _split_units(body: String) -> Array:
	var units: Array = []
	for ln in body.split("\n"):
		var segs := str(ln).split("|")
		for i in segs.size():
			units.append({"t": str(segs[i]).strip_edges(), "b": i == 0})
	return units


## Dialogue supports the same "|" pause marks: the text renders on one line
## ("a|b" -> "a b"), but the typewriter stops at each "|".
func _setup_dialogue(body: String) -> void:
	var segs: Array = []
	for part in body.split("|"):
		segs.append(str(part).strip_edges())
	var joined := PackedStringArray()
	for s in segs:
		joined.append(str(s))
	text_label.text = " ".join(joined)
	_dlg_stops = []
	var vis := 0
	for i in segs.size():
		if i > 0:
			vis += 1
		vis += _visible_len(str(segs[i]))
		_dlg_stops.append(vis)
	_dlg_seg = 0
	_char_count = vis
	_char_timer = 0.0
	text_label.visible_characters = 0
	_revealing = vis > 0
	if not _revealing:
		_present_choices()


## Visible character count (BBCode tags excluded) - matches how
## RichTextLabel.visible_characters counts.
func _visible_len(s: String) -> int:
	var n := 0
	var in_tag := false
	for i in s.length():
		var code := s.unicode_at(i)
		if code == 91:        # [
			in_tag = true
		elif code == 93:      # ]
			in_tag = false
		elif not in_tag:
			n += 1
	return n


## The visible page as one string: new-line units follow a "\n", pause
## continuations follow a space.
func _page_text() -> String:
	var out := ""
	for i in _page.size():
		var u: Dictionary = _page[i]
		if i > 0:
			out += "\n" if bool(u.get("b", true)) else " "
		out += str(u.get("t", ""))
	return out


func _render_narration(reset := false) -> void:
	narration_label.text = _page_text()
	_narr_target = narration_label.get_total_character_count()
	if reset or _narr_pos > float(_narr_target):
		_narr_pos = 0.0
	narration_label.visible_characters = int(_narr_pos)
	_narr_typing = _narr_pos < float(_narr_target)


## True when the lines on the current page fit inside the visible area.
func _narration_fits() -> bool:
	return narration_label.size.y <= 0.0 or narration_label.get_content_height() <= narration_label.size.y


## The just-added line made the page overflow: flip to a fresh page on it.
func _flip_page() -> void:
	if _page.size() <= 1:
		return
	var last: Dictionary = _page[_page.size() - 1]
	_page = [{"t": str(last.get("t", "")), "b": true}]
	_render_narration(true)


## EVENT: a brief shake of the visible text areas.
func _shake() -> void:
	var targets: Array[Control] = [box, narration_label]
	for n in targets:
		if not n.visible:
			continue
		var base: Vector2 = n.position
		var tw := create_tween()
		for i in 5:
			tw.tween_property(n, "position", base + Vector2(randf_range(-9.0, 9.0), randf_range(-7.0, 7.0)), 0.03)
		tw.tween_property(n, "position", base, 0.06)


func _speaker_name(node: Dictionary) -> String:
	var spk := str(node.get("speaker", ""))
	if spk == "Player" or spk == "{player}":
		return GameState.display_name()
	return spk


## Displayed text: "@ stage" directions become an italic block on top, and the
## node's sticky MODES add alignment / size via BBCode.
func _compose_text(node: Dictionary) -> String:
	var shown: Array[String] = []
	for d in node.get("staging", []):
		var parts := str(d).split(" ", true, 1)
		if parts.size() == 2 and parts[0] == "stage":
			shown.append("(%s)" % parts[1])
	var t := str(node.get("text", "")).replace("{player}", GameState.display_name())
	if not shown.is_empty():
		t = "[i]%s[/i]\n%s" % ["\n".join(shown), t]

	var modes: Dictionary = node.get("modes", {})
	match str(modes.get("align", "left")):
		"center":
			t = "[center]%s[/center]" % t
		"right":
			t = "[right]%s[/right]" % t
	match str(modes.get("size", "normal")):
		"small":
			t = "[font_size=22]%s[/font_size]" % t
		"large":
			t = "[font_size=40]%s[/font_size]" % t
	return DOSSIER_DATA.mark_up(t)


## Inline shorthand lives in inline_marks.gd (shared with the dossier). See there.
func _inline(s: String) -> String:
	return INLINE_MARKS.apply(s)


func _has_staging(node: Dictionary, verb: String) -> bool:
	for d in node.get("staging", []):
		var parts := str(d).split(" ", true, 1)
		if parts.size() >= 1 and parts[0] == verb:
			return true
	return false


func _staging_arg(node: Dictionary, verb: String) -> String:
	for d in node.get("staging", []):
		var parts := str(d).split(" ", true, 1)
		if str(parts[0]) == verb:
			return str(parts[1]).strip_edges() if parts.size() > 1 else ""
	return ""


## EVENT: a brief screen glitch - distorts the whole frame (feed failing).
func _start_glitch(duration: float) -> void:
	if glitch == null or glitch.material == null:
		return
	var tw := create_tween()
	tw.tween_method(_set_glitch, 1.0, 0.0, duration)


func _set_glitch(v: float) -> void:
	glitch.material.set_shader_parameter("intensity", v)


func _load_texture(name: String) -> Texture2D:
	if name == "":
		return null
	if name.begins_with("res://"):
		return load(name) as Texture2D
	for ext in IMG_EXTS:
		var p := "%s%s.%s" % [IMG_DIR, name, ext]
		if ResourceLoader.exists(p):
			return load(p) as Texture2D
	return null


## EVENT (sticky): swap the full-screen illustration behind the text.
## "@ img black" / "@ img white" just set the backdrop colour - no file needed.
func _set_image(name: String) -> void:
	if name == "" or name == "none" or name == "off":
		_clear_image()
		bg_color.color = BG_DEFAULT
		return
	if name == "black" or name == "white":
		_clear_image()
		bg_color.color = Color(0, 0, 0, 1) if name == "black" else Color(1, 1, 1, 1)
		return
	var tex := _load_texture(name)
	if tex == null:
		push_warning("VN: missing image '%s' (expected %s%s.png|webp|jpg)" % [name, IMG_DIR, name])
		return
	if tex == bg_image.texture:
		return   # same illustration: keep the current zoom/pan, don't re-fade
	_clear_image()
	bg_color.color = BG_DEFAULT
	bg_image.texture = tex
	_zoom_factor = 1.0
	_pan = Vector2.ZERO
	_pan_warned = false
	_set_sat(1.0)
	# Float the plate free of the scene's anchors so size/position are ours to
	# drive, then size it to just cover the frame. Whatever it overhangs is the
	# pan room - a portrait plate overhangs vertically a great deal.
	bg_image.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	var vp := get_viewport_rect().size
	var ts := tex.get_size()
	var cover := maxf(vp.x / ts.x, vp.y / ts.y)
	bg_image.size = ts * cover
	bg_image.pivot_offset = bg_image.size * 0.5
	_apply_camera(0.0)
	bg_image.modulate.a = 0.0
	_img_fade_tween = create_tween()
	_img_fade_tween.tween_property(bg_image, "modulate:a", 1.0, 0.25)


func _clear_image() -> void:
	if _img_fade_tween != null and _img_fade_tween.is_valid():
		_img_fade_tween.kill()
	if _cam_tween != null and _cam_tween.is_valid():
		_cam_tween.kill()
	if _sat_tween != null and _sat_tween.is_valid():
		_sat_tween.kill()
	bg_image.texture = null
	bg_image.scale = Vector2.ONE
	bg_image.modulate.a = 1.0
	_zoom_factor = 1.0
	_pan = Vector2.ZERO
	_pan_warned = false
	_set_sat(1.0)


## EVENT: fade the whole screen to black over [duration] seconds (default 1.5).
func _fade_to_black(duration: float) -> void:
	if fade == null:
		return
	fade.visible = true
	if _screen_fade_tween != null and _screen_fade_tween.is_valid():
		_screen_fade_tween.kill()
	if duration <= 0.0:
		fade.color.a = 1.0
		return
	fade.color.a = 0.0
	_screen_fade_tween = create_tween()
	_screen_fade_tween.tween_property(fade, "color:a", 1.0, duration)


## Clears a screen fade ("@ fade off"); also called when a new scene loads.
func _fade_reset() -> void:
	if fade == null:
		return
	if _screen_fade_tween != null and _screen_fade_tween.is_valid():
		_screen_fade_tween.kill()
	fade.color.a = 0.0
	fade.visible = false


## EVENT: zoom the illustration. "@ zoom 1.15" (factor, default 1.1). "@ zoom 1" resets.
func _zoom(factor: float) -> void:
	if bg_image.texture == null:
		return
	_zoom_factor = maxf(factor, 1.0)
	_apply_camera(0.35)


## EVENT: pan the illustration. dx/dy shift the visible window, in px at the
## 960x540 design size, from the camera's point of view - so "+y" pans UP toward
## the sky. "@ pan 0 0" recentres.
func _apply_pan(arg: String) -> void:
	if bg_image.texture == null:
		return
	var parts := arg.split(" ", false)
	if parts.size() < 2:
		_pan = Vector2.ZERO
		_apply_camera(0.35)
		return
	var dur := float(parts[2]) if parts.size() >= 3 else 0.35
	_pan = Vector2(float(parts[0]), float(parts[1]))
	_apply_camera(dur)


## EVENT: illustration saturation. 1 = untouched, 0 = greyscale, >1 = over-hot.
func _apply_sat(arg: String) -> void:
	if bg_image.texture == null:
		return
	var parts := arg.split(" ", false)
	if parts.size() < 1:
		return
	var v := float(parts[0])
	var dur := float(parts[1]) if parts.size() >= 2 else 0.35
	if dur <= 0.0:
		_set_sat(v)
		return
	if _sat_tween != null and _sat_tween.is_valid():
		_sat_tween.kill()
	_sat_tween = create_tween()
	_sat_tween.tween_method(_set_sat, _get_sat(), v, dur)


func _get_sat() -> float:
	var m := bg_image.material
	if m is ShaderMaterial:
		return float((m as ShaderMaterial).get_shader_parameter("saturation"))
	return 1.0


func _set_sat(v: float) -> void:
	var m := bg_image.material
	if m is ShaderMaterial:
		(m as ShaderMaterial).set_shader_parameter("saturation", v)


## Drive the plate's scale and position together. The plate is sized to just
## cover the frame; zoom scales it up and pan slides it inside the overhang.
func _apply_camera(dur: float) -> void:
	if bg_image.texture == null:
		return
	var vp := get_viewport_rect().size
	var z := maxf(_zoom_factor, 1.0)
	var base := bg_image.size
	var room := (base * z - vp) * 0.5
	var want := _pan
	_pan.x = clampf(_pan.x, -room.x, room.x)
	_pan.y = clampf(_pan.y, -room.y, room.y)
	if not _pan_warned and (want - _pan).length() > 1.0:
		_pan_warned = true
		push_warning("VN: pan clamped. This plate only has %.0f x %.0f px of room at zoom %.2f - use a taller plate, or raise @ zoom first." % [room.x, room.y, z])
	var to_pos := (vp - base) * 0.5 + Vector2(-_pan.x, _pan.y)
	var to_scale := Vector2(z, z)
	if _cam_tween != null and _cam_tween.is_valid():
		_cam_tween.kill()
	if dur <= 0.0:
		bg_image.scale = to_scale
		bg_image.position = to_pos
		return
	_cam_tween = create_tween()
	_cam_tween.set_parallel(true)
	_cam_tween.tween_property(bg_image, "scale", to_scale, dur)
	_cam_tween.tween_property(bg_image, "position", to_pos, dur)


## "@ file <id>": the story files a dossier entry. Only the first time announces it.
func _file_entries(node: Dictionary) -> void:
	for d in node.get("staging", []):
		var parts := str(d).split(" ", true, 1)
		if str(parts[0]) == "file" and parts.size() > 1:
			var id := str(parts[1]).strip_edges()
			if id != "" and not GameState.has_flag("file:" + id):
				GameState.set_flag("file:" + id)
				filed.emit(id)


## Plays any @ sfx / @ music directives attached to this line.
func _handle_audio(node: Dictionary) -> void:
	for d in node.get("staging", []):
		var parts := str(d).split(" ", true, 1)
		if parts.size() < 2:
			continue
		if parts[0] == "sfx":
			_play_sfx(parts[1].strip_edges())
		elif parts[0] == "music":
			_play_music(parts[1].strip_edges())


func _load_sound(name: String, dir: String) -> AudioStream:
	if name == "":
		return null
	if name.begins_with("res://"):
		return load(name) as AudioStream
	for ext in SFX_EXTS:
		var p := "%s%s.%s" % [dir, name, ext]
		if ResourceLoader.exists(p):
			return load(p) as AudioStream
	return null


func _play_sfx(name: String) -> void:
	var s := _load_sound(name, SFX_DIR)
	if s == null:
		push_warning("VN: missing sfx '%s' (expected %s%s.ogg|wav|mp3)" % [name, SFX_DIR, name])
		return
	sfx_player.stream = s
	sfx_player.play()


func _play_music(name: String) -> void:
	if name == "" or name == "stop":
		music_player.stop()
		return
	var s := _load_sound(name, MUSIC_DIR)
	if s == null:
		push_warning("VN: missing music '%s' (expected %s%s.ogg|wav|mp3)" % [name, MUSIC_DIR, name])
		return
	if music_player.stream == s and music_player.playing:
		return
	if s is AudioStreamOggVorbis:
		s.loop = true
	elif s is AudioStreamMP3:
		s.loop = true
	elif s is AudioStreamWAV:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	music_player.stream = s
	music_player.play()


func _show_name_input() -> void:
	name_panel.visible = true
	name_input.text = GameState.player_name
	name_input.grab_focus()


func _on_name_submitted(_text: String) -> void:
	_confirm_name()


func _confirm_name() -> void:
	GameState.set_player_name(name_input.text)
	name_panel.visible = false
	name_label.text = _speaker_name(_nodes["nodes"][_node_id])


func _clear_choices() -> void:
	for c in choices.get_children():
		c.queue_free()


func _process(delta: float) -> void:
	_tick_auto(delta)
	_skip_step()
	if _narr_typing and narration_label.visible:
		_narr_pos += _narr_speed * SETTINGS.text_speed * delta
		if _narr_pos >= float(_narr_target):
			_narr_pos = float(_narr_target)
			_narr_typing = false
		narration_label.visible_characters = int(_narr_pos)
	if not _revealing:
		return
	var stop: int = _dlg_stops[_dlg_seg] if _dlg_seg < _dlg_stops.size() else 0
	_char_timer += delta * _dlg_speed * SETTINGS.text_speed
	if int(_char_timer) >= stop:
		_char_timer = float(stop)
		text_label.visible_characters = stop
		_revealing = false
		if _dlg_seg + 1 >= _dlg_stops.size():
			_present_choices()
		# else: paused at a "|" - wait for a click
	else:
		text_label.visible_characters = int(_char_timer)


func _present_choices() -> void:
	var node: Dictionary = _nodes["nodes"][_node_id]
	var opts: Array = node.get("choices", [])
	if opts.is_empty():
		hint.text = "click / space"
		return
	for o in opts:
		var b := Button.new()
		b.text = str(o.get("text", "..."))
		b.pressed.connect(_choose.bind(o))
		choices.add_child(b)


func _choose(option: Dictionary) -> void:
	_mark_read()
	HISTORY.record("", str(option.get("text", "")), true)
	_apply_effects(option.get("effects", {}))
	_goto(str(option.get("goto", "")))


func _apply_effects(effects: Dictionary) -> void:
	for k in effects.keys():
		GameState.add_stat(str(k), int(effects[k]))


## A click on an underlined term opens its file and must NOT also advance the line.
func _on_term_clicked(meta: Variant) -> void:
	term_clicked.emit(str(meta))


## The mouse wheel up opens History. Caught before the text labels, which would scroll.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
		if not (name_panel.visible or _phone.visible or _ended):
			get_viewport().set_input_as_handled()
			history_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if name_panel.visible or _phone.visible or _ended:
		return   # name entry is modal
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _link_hover > 0:
			return   # that click belongs to a dossier link
		_auto_delay = 0.0        # a click always wins the race with the timer
		_advance()
	elif event is InputEventKey and event.pressed and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER):
		_auto_delay = 0.0
		_advance()


## EVENT: "@ auto [seconds]" - play this node through by itself, then leave it.
##
## It is a DRIVER, not a timer over one line. _advance() is a state machine:
## finish the typing, append the next narration unit, finish the reveal, step to
## the next dialogue segment, and only then leave the node. So this calls it on a
## schedule and stops when the node changes or a choice is presented.
##
## The first tick waits for the typing to finish, so a line is never cut off
## mid-word. Any click disarms it. Default is 1.2 s.
func _tick_auto(delta: float) -> void:
	if _auto_delay <= 0.0 or name_panel.visible or _phone.visible or _ended:
		return
	if _narr_typing or _revealing:
		return
	if _node_id == "" or not _nodes.get("nodes", {}).has(_node_id):
		return
	var node: Dictionary = _nodes["nodes"][_node_id]
	if node.has("choices") and not node["choices"].is_empty():
		_auto_delay = 0.0        # waiting on the player; stop driving
		return
	_auto_left -= delta
	if _auto_left <= 0.0:
		_auto_left = _auto_delay
		_advance()


func _advance() -> void:
	if name_panel.visible or _phone.visible or _ended:
		return
	# Narration types out letter by letter; a click finishes the line, and
	# the next click adds the next line. It only turns the page at the
	# screen bottom or an "@ page".
	if narration_label.visible and _narr_typing:
		_narr_pos = float(_narr_target)
		narration_label.visible_characters = int(_narr_pos)
		_narr_typing = false
		return
	if narration_label.visible and _narr_shown < _narr_units.size():
		var unit: Dictionary = _narr_units[_narr_shown]
		_page.append(unit)
		_narr_shown += 1
		if bool(unit.b):
			HISTORY.record("", str(unit.t))
		else:
			HISTORY.append_to_last(str(unit.t))
		_render_narration()
		if not _narration_fits():
			_flip_page()
		return
	if _revealing:
		var stop: int = _dlg_stops[_dlg_seg] if _dlg_seg < _dlg_stops.size() else 0
		_char_timer = float(stop)
		text_label.visible_characters = stop
		_revealing = false
		if _dlg_seg + 1 >= _dlg_stops.size():
			_present_choices()
		return
	if box.visible and _dlg_seg + 1 < _dlg_stops.size():
		_dlg_seg += 1
		_revealing = true
		return
	var node: Dictionary = _nodes["nodes"][_node_id]
	if node.has("choices") and not node["choices"].is_empty():
		return   # a choice is required
	if chapter_file.is_empty():
		match _staging_arg(node, "call"):
			"first_shot":
				if GameState.start_first_shot() != OK:
					hint.text = "Progress could not be saved. Click to retry."
				elif not _handed_off:
					_mark_read()
					_handed_off = true
					call_requested.emit("first_shot")
				return
			"phone":
				if not _receipt_opened and phone_button.visible:
					_receipt_opened = true
					_continue_after_phone = true
					_open_phone()
					return
	_mark_read()
	var nxt := str(node.get("next", ""))
	if nxt == "":
		_finish()
	else:
		_goto(nxt, true)


func _finish() -> void:
	if chapter_file.is_empty():
		if GameState.advance_chapter() != OK:
			hint.text = "Progress could not be saved. Click to retry."
			return
		if not GameState.current_chapter().is_empty():
			_open_chapter()
			return
	_end_story()


func _end_story() -> void:
	_ended = true
	print("VN end. ", GameState.debug_line())
	hint.text = "— end —"
	finished.emit({})
