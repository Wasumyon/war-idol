extends Node
## Ticket 015: no restarts. The finales (bailed, complete, early), the x2 while the rig burns,
## slow-motion tier 3, the line sets, the results card, the result and the calendar's pay.
## Run with --fixed-fps 60 (tools/run_tests.ps1 does it for runner_*).

const RUN := preload("res://minigames/runner/run.tscn")
const SEGMENT := preload("res://minigames/runner/runner_segment.tscn")
const CALENDAR := preload("res://calendar/calendar.gd")
const DATA := preload("res://calendar/calendar_data.gd")


## A run that films one fixed subject (as in runner_routes).
class FilmingRun extends "res://minigames/runner/run.gd":
	var subject: Area3D

	func _film_target():
		return subject


class Subject extends Area3D:
	var tier := 3
	var value := 2.0
	var type_name := "test_subject"


var _failures := 0


func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		_failures += 1


func _ready() -> void:
	_start.call_deferred()


func _start() -> void:
	_check_bailed()
	_check_bonus()
	_check_tier3()
	_check_complete()
	await _check_early()
	_check_line_sets()
	_check_payouts()
	await _check_release_r()
	Engine.time_scale = 1.0
	print("runner bail out: %d failures" % _failures)
	get_tree().quit(1 if _failures else 0)


## A run with no world of its own: nothing spawns and nothing moves unless the test steps it.
func _inert_run(script: Script = null) -> Node:
	var run: Node = RUN.instantiate()
	if script != null:
		run.set_script(script)
	run.skip_rev_up = true
	run.rng = RandomNumberGenerator.new()
	run.rng.seed = 5
	add_child(run)
	run.set_physics_process(false)
	run.set_process(false)
	run.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
	run.player.set_physics_process(false)
	return run


func _hit(run: Node) -> void:
	run._iframe = 0.0
	run.on_player_hit()


func _check_bailed() -> void:
	var run := _inert_run()
	var def: RouteDef = run.route_def
	_check(def.finale_seconds == 6.0 and is_equal_approx(def.finale_scale, 0.8) and def.finale_mult == 2.0
		and def.early_seconds == 3.0, "finale defaults: 6 s, 0.8 speed, x2; early 3 s")
	_hit(run)
	_hit(run)
	_check(run.shields == 1 and not run.finale_active, "two hits cost two shields")
	_hit(run)
	_check(run.shields == 0 and run.finale_active and run.outcome == "bailed" and run.run_active,
		"the third hit starts the bailed finale; the run goes on")
	_check(run.finale_burning and run._fire != null and run._fire.get_parent() == run.player
		and run._warm != null, "the rig burns and the screen edge warms")
	_check(not run.shields_label.text.contains("RUN OVER"), "no RUN OVER")
	for i in 5:
		run._physics_process(1.0)
	_check(run.run_active and is_equal_approx(run.finale_left, 1.0), "the run keeps going through the finale")
	_check(run.time_label.text == "00:01", "the timer shows the finale's last seconds")
	_hit(run)
	_check(run.shields == 0 and run.finale_active, "a hit in the finale costs nothing and starts no second finale")
	run._physics_process(1.0)
	_check(not run.run_active and not run.finale_active, "the run stops when the finale's seconds run out")
	_check(run.card.visible and run.card.text.contains("Followers this run")
		and run.card.text.contains("Enter or click to continue"), "then the results card shows")
	_check(run.get_node("Spawner").process_mode == Node.PROCESS_MODE_DISABLED, "the world is frozen")
	var r: Dictionary = run.result()
	_check(r.keys() == ["outcome", "followers", "money", "grazes", "snaps", "finale"]
		and r.outcome == "bailed" and r.finale == true, "the result says bailed, with the burning finale")
	run.free()


## Filming and snaps pay finale_mult while the rig burns; grazes pay as normal.
func _check_bonus() -> void:
	var run := _inert_run(FilmingRun)
	var subject := Subject.new()
	run.add_child(subject)
	subject.position = Vector3(0, 2, -50)
	run.subject = subject
	run._physics_process(0.1)
	var before: float = run.followers
	run._on_grazed({"followers": 60.0, "chain": 1, "side": 1})
	var graze_before: float = run.followers - before
	run.shields = 1
	run.fatigue = FilmFatigue.new()
	_hit(run)
	_check(run.outcome == "bailed", "bonus run: the last shield starts the finale")
	var f0: float = run.followers
	run._physics_process(0.1)
	var during: float = run.followers - f0
	_check(is_equal_approx(during, before * 2.0), "filming in the burning finale pays x2 (%.2f vs %.2f)" % [during, before])
	var g0: float = run.followers
	run._on_grazed({"followers": 60.0, "chain": 1, "side": 1})
	_check(is_equal_approx(run.followers - g0, graze_before), "a graze in the finale pays as normal")
	run.free()


## Tier 3 eases in, holds the world at finale_scale, and beats a weaker tier.
func _check_tier3() -> void:
	var d := TimeDirector.new()
	d.start_finale(0.8, 0.3)
	d.step(0.15, false)
	_check(d.scale() < 1.0 and d.scale() > 0.8, "tier 3 eases in")
	d.step(0.2, false)
	_check(is_equal_approx(d.scale(), 0.8) and d.active_tier() == 3, "and holds at 0.8")
	d.step(0.05, true) # a brief aim: tier 2 barely eased in, weaker than the finale
	_check(d.aim_scale() > 0.8 and is_equal_approx(d.scale(), 0.8) and d.active_tier() == 3,
		"tier 3 wins over a weaker tier")
	d.step(0.0, false)
	for i in 50:
		d.step(0.1, false)
	_check(is_equal_approx(d.scale(), 0.8), "tier 3 holds through 5 s")
	d.trigger_close_call()
	_check(is_equal_approx(d.scale(), TimeDirector.CLOSE_SCALE), "a stronger close call still wins while it lasts")
	d.reset()
	_check(is_equal_approx(d.scale(), 1.0), "reset ends tier 3")

	var run := _inert_run()
	run.shields = 1
	_hit(run)
	for i in 30:
		run._process(0.0)
		run.director.step(0.02, false) # real time is tiny between headless calls: feed it
	run._process(0.0)
	_check(is_equal_approx(Engine.time_scale, 0.8), "the burning finale slows the world to 0.8")
	run._end_run()
	_check(is_equal_approx(Engine.time_scale, 1.0), "the card brings time back to normal")
	run.free()


func _check_complete() -> void:
	var run := _inert_run()
	run._on_route_time_up()
	_check(run.finale_active and run.outcome == "complete" and run.shields == 3, "the timer running out gives complete")
	_check(not run.finale_burning and run.finale_bonus() == 1.0 and run._fire == null and run._warm == null,
		"complete has no fire and no x2")
	_check(is_equal_approx(run.finale_length, 6.0) and run.director._finale_target == 0.8,
		"complete has the same 6 s at tier 3")
	_check(run.line_set == "complete" and run.subtitles.shown_lines.size() == 1
		and run.subtitles.shown_lines[0].contains("[placeholder]"), "complete plays its own placeholder line")
	for i in 6:
		run._physics_process(1.0)
	_check(not run.run_active and run.result().outcome == "complete" and run.result().finale == false,
		"and ends with a complete result")
	run.free()


func _check_early() -> void:
	# In the rev-up the key does nothing.
	var seg := SEGMENT.instantiate()
	seg.begin({"zone": "supply_road", "seed": 3})
	add_child(seg)
	await get_tree().process_frame
	var rev: Node = seg._run
	rev.step_bail_hold(2.0, true)
	_check(rev.rev_up_active and not rev.finale_active and rev.bail_hold == 0.0, "no early bail-out in the rev-up")
	seg.free()

	var run := _inert_run()
	run.step_bail_hold(0.5, true)
	_check(not run.finale_active and run.bail_ring.visible and is_equal_approx(run.bail_ring.progress, 0.5),
		"holding the key fills the ring")
	run.step_bail_hold(0.1, false)
	_check(run.bail_hold == 0.0 and not run.bail_ring.visible, "letting go resets it")
	run.step_bail_hold(0.6, true)
	run.step_bail_hold(0.5, true)
	_check(run.finale_active and run.outcome == "early" and is_equal_approx(run.finale_length, 3.0),
		"a full second turns back early: a 3 s finale")
	_check(run.director._finale_target == 1.0 and not run.finale_burning and run.finale_bonus() == 1.0,
		"early has no slow motion, no fire, no x2")
	_check(run.line_set == "early", "early plays its own line set")
	_hit(run)
	_check(run.shields == 3, "a hit after turning back costs nothing")
	run.step_bail_hold(2.0, true)
	_check(run.outcome == "early", "the key does nothing in a finale")
	for i in 3:
		run._physics_process(1.0)
	_check(not run.run_active and run.result().outcome == "early" and run.card.visible,
		"the early finale ends with the card")
	run.free()


func _check_line_sets() -> void:
	_check(BailOutLines.pick("bailed", 0.2, 100.0, 1000.0) == "bailed_cut_short", "shields gone in the first half: cut short")
	_check(BailOutLines.pick("bailed", 0.8, 100.0, 1000.0) == "bailed_barely", "shields gone in the second half: barely")
	_check(BailOutLines.pick("bailed", 0.3, 1600.0, 1000.0) == "bailed_huge", "shields gone with a high score: huge")
	_check(BailOutLines.pick("bailed", 0.3, 1400.0, 1000.0) == "bailed_cut_short", "below 1.5x typical is not huge")
	_check(BailOutLines.pick("complete", -1.0, 99999.0, 1.0) == "complete"
		and BailOutLines.pick("early", -1.0, 99999.0, 1.0) == "early", "complete and early have their own sets")
	_check(BailOutLines.lines("bailed_barely")[0] == "MC: \"Alright! That's as much as she can take.\"",
		"the bailed sets use the director's example")

	var run := _inert_run()
	run.elapsed = run.route_def.duration * 0.25
	run.shields = 1
	_hit(run)
	_check(run.line_set == "bailed_cut_short" and run.subtitles.visible
		and run.subtitles.shown_lines[0] == BailOutLines.DIRECTOR_EXAMPLE[0], "a run cut short plays its lines over the finale")
	for i in 6:
		run._physics_process(1.0)
	_check(run.subtitles.shown_lines.size() == 3, "all three lines play within the finale")
	run.free()
	run = _inert_run()
	run.elapsed = run.route_def.duration * 0.75
	run.shields = 1
	_hit(run)
	_check(run.line_set == "bailed_barely", "a run that went past halfway plays barely")
	run.free()
	run = _inert_run()
	run.elapsed = run.route_def.duration * 0.75
	run.followers = run.route_def.typical_followers * 2.0
	run.shields = 1
	_hit(run)
	_check(run.line_set == "bailed_huge", "a high score plays huge")
	run.free()


func _check_payouts() -> void:
	var zones := {"d03_frontline": "perimeter", "offer_runner_easy": "supply_road", "offer_runner_hard": "sulfur_pits"}
	for id: String in zones:
		var seg: Dictionary = DATA.SEGMENTS[id]
		var pay: Dictionary = seg.get("pay", {})
		_check(pay.has("followers") and pay.has("money") and float(pay.followers) > 0.0 and float(pay.money) > 0.0,
			id + " has pay scales")
		_check(seg.get("outcomes", {}).is_empty(), id + " has no per-outcome amounts left")
		for outcome in ["bailed", "complete", "early"]:
			var out := CALENDAR.outputs_for(id, {"outcome": outcome, "followers": 12345, "money": 6789})
			var ok: bool = out.get("followers") == int(12345.0 * float(pay.followers)) \
				and out.get("money") == int(6789.0 * float(pay.money))
			if id == "d03_frontline":
				ok = ok and out.get("flags", {}).get("perimeter_filmed") == true
			_check(ok, "%s pays the scaled run totals on %s%s" % [id, outcome,
				" and gives perimeter_filmed" if id == "d03_frontline" else ""])
	var plain := CALENDAR.outputs_for("d02_keno_evening", {"followers": 500, "money": 500})
	_check(not plain.has("followers") and not plain.has("money"), "a segment without pay behaves as before")


func _check_release_r() -> void:
	var seg := SEGMENT.instantiate()
	seg.begin({"zone": "supply_road", "seed": 9, "rev_up": false})
	seg.release_like = true
	var results: Array[Dictionary] = []
	seg.finished.connect(func(r: Dictionary) -> void: results.append(r))
	add_child(seg)
	await get_tree().process_frame
	var run: Node = seg._run
	run._end_run()
	var key := InputEventKey.new()
	key.keycode = KEY_R
	key.pressed = true
	seg._unhandled_input(key)
	await get_tree().process_frame
	_check(seg._run == run and results.is_empty(), "R restarts nothing in a release-like run")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	seg._unhandled_input(click)
	_check(results.is_empty(), "a click the moment the card appears is ignored (the duck button may be held)")
	run.card._shown_us -= int(ResultsCard.INPUT_DELAY * 1.0e6) + 1
	seg._unhandled_input(click)
	_check(results.size() == 1 and results[0].outcome == "complete", "a click on the card continues")
	seg.free()
