extends "res://vn_engine/game.gd"
## The shared VN engine's state autoload (registered under the name the engine looks for),
## with War Idol's hooks. Ticket 017; plan: docs/vn_migration_plan.md §4.
##
## GameState stays the campaign of record. While an engine scene plays, this node holds the
## live copy of the stats, flags, name, followers, money and day: the wrapper
## (story/vn_segment.gd) copies them in from GameState when the scene starts (copy_in) and
## hands them back when it ends (vn_state / write_back). Rollback and the engine's saves work
## on this copy only.
##
## The engine never learns about GameState. Only this file and the wrapper do.

const DOSSIER_DATA := preload("res://dossier/dossier_data.gd")
const GLITCH_FX := preload("res://dossier/glitch_effect.gd")

## The marks the engine's inline pass reads; a bare one left in the text after the dossier's
## own pass is a literal, so it is escaped for the engine (see filter_text).
const INLINE_CHARS := ["*", "_", "`", "^", ","]


## GameState -> here. Called by the wrapper when a scene (or a chain of them) starts.
func copy_in() -> void:
	for key in stats.keys():
		stats[key] = 0
	for key in GameState.stats:
		stats[key] = int(GameState.stats[key])
	flags = GameState.flags.duplicate(true)
	player_name = GameState.player_name
	followers = GameState.followers
	money = GameState.money
	day = GameState.day


## The live copy as a plain Dictionary: what a finished scene hands back in its result.
func vn_state() -> Dictionary:
	return {
		"stats": stats.duplicate(true),
		"flags": flags.duplicate(true),
		"player_name": player_name,
		"followers": followers,
		"money": money,
		"day": day,
	}


## A vn_state -> GameState, in memory only (the caller commits it with its own save).
static func write_back(state: Dictionary) -> void:
	for key in state.get("stats", {}):
		GameState.stats[key] = int(state.stats[key])
	for key in state.get("flags", {}):
		GameState.flags[key] = bool(state.flags[key])
	GameState.player_name = str(state.get("player_name", GameState.player_name))
	GameState.followers = int(state.get("followers", GameState.followers))
	GameState.money = int(state.get("money", GameState.money))
	GameState.day = int(state.get("day", GameState.day))


## Script conditions: the live copy first, then names only War Idol keeps (rig_debt,
## first_shot_outcome, dossier flags set outside the scene...).
func get_value(key: String) -> Variant:
	if stats.has(key) or flags.has(key):
		return super(key)
	if GameState.stats.has(key):
		return int(GameState.stats[key])
	if GameState.flags.has(key):
		return bool(GameState.flags[key])
	var v: Variant = GameState.get(key) if key in GameState else null
	if v is bool or v is int or v is float:
		return v
	if v is String:
		return v != ""
	return 0


## Dossier terms underlined and clickable, [[id|shown]] links, {{text|flag}} glitch spans.
## DOSSIER_DATA.mark_up also runs the inline marks, which the engine runs again after this;
## so every mark it left bare (a literal one) is escaped, or the engine would pair them.
func filter_text(text: String, _purpose: String) -> String:
	return escape_marks(DOSSIER_DATA.mark_up(text))


## Backslash every inline mark outside BBCode tags ("[url=a_b]" keeps its "_").
static func escape_marks(t: String) -> String:
	var out := ""
	var in_tag := false
	for i in t.length():
		var c := t[i]
		if c == "[":
			in_tag = true
		elif c == "]":
			in_tag = false
		elif not in_tag and c in INLINE_CHARS:
			out += "\\"
		out += c
	return out


## The dossier's [glitch] span effect, on both text labels.
func text_effects() -> Array:
	return [GLITCH_FX.new()]


## Read lines live in GameState's store (user://read_lines.save), whose key formula is the
## engine's line_key(): scene path, speaker and text. Lines read in the old player stay read.
func is_line_read(key: String) -> bool:
	return GameState.is_read(key)


func mark_line_read(key: String) -> void:
	GameState.mark_read(key)
