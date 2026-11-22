extends Node
## The runner as a calendar segment. Wraps run.tscn behind the segment contract:
## begin({route, zone, seed?, start_t?, debug_run?, rev_up?}), then
## finished({outcome, followers, money, grazes, snaps, finale}); outcome is "bailed", "complete"
## or "early" (run.gd). A run never restarts in a release build: R is a debug-build tester tool.
## Never changes scene, advances the day or writes the save; Main applies results.

signal finished(result: Dictionary)

const RUN := preload("res://minigames/runner/run.tscn")
const KEYS := {
	&"turnLeft": [KEY_A, KEY_LEFT],
	&"turnRight": [KEY_D, KEY_RIGHT],
	&"accelerate": [KEY_W, KEY_UP],
	&"brake": [KEY_DOWN],
	&"jump": [KEY_SPACE],
}

var _args := {}
var _run: Node
var _done := false
var _restarted := false # R was pressed: the next run uses the shorter rev-up
var release_like := false # tests: behave as a release build (no R restart)


func _init() -> void:
	for action: StringName in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: Key in KEYS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)


func begin(args: Dictionary) -> void:
	_args = args


func _ready() -> void:
	_start_run()


func can_restart() -> bool:
	return OS.is_debug_build() and not release_like


## Debug builds only: frees the current run and starts a fresh one. Nothing outside this node reloads.
func restart() -> void:
	if _done or not can_restart():
		return
	if _run != null:
		_run.queue_free()
		remove_child(_run)
	_restarted = true
	_start_run()


func _start_run() -> void:
	_run = RUN.instantiate()
	_run.route_def = RouteDef.load_zone(str(_args.get("zone", "")))
	_run.start_t = clampf(float(_args.get("start_t", 0.0)), 0.0, 1.0) if OS.is_debug_build() else 0.0
	_run.debug_run = OS.is_debug_build() and bool(_args.get("debug_run", false))
	var generator := RandomNumberGenerator.new()
	if _args.has("seed"):
		generator.seed = int(_args.seed)
	else:
		generator.randomize()
	_run.rng = generator
	_run.restart = _restarted
	_run.skip_rev_up = OS.is_debug_build() and not bool(_args.get("rev_up", true))
	add_child(_run)


## Ends the segment with the current run's result. Only valid once the run is over.
func continue_run() -> void:
	if _done or _run == null or _run.run_active:
		return
	_done = true
	finished.emit(_run.result())


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _card_ready():
			continue_run()
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_R:
		restart()
	elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
		continue_run()


## A click continues only once the card has been up a moment (the duck button is the left
## mouse button, so the player may still be holding it when the run ends).
func _card_ready() -> bool:
	return _run != null and not _run.run_active and _run.card != null and _run.card.ready_for_input()
