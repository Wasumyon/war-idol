extends Node
## Ticket 010: the runner's rev-up and ROUTE LOCKED overlay, and the edge bump.
## Run with --fixed-fps 60 (tools/run_tests.ps1 does it for runner_*).

const SEGMENT := preload("res://minigames/runner/runner_segment.tscn")

var _failures := 0
var _bumps: Array[int] = []


func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		_failures += 1


func _ready() -> void:
	await get_tree().process_frame
	_check_overlay_data()
	await _check_first_run()
	await _check_restart()
	await _check_start_t()
	await _check_bump()
	print("runner rev-up: %d failures" % _failures)
	get_tree().quit(1 if _failures else 0)


func _segment(args: Dictionary) -> Node:
	var seg := SEGMENT.instantiate()
	seg.begin(args)
	add_child(seg)
	return seg


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _hostile_count() -> int:
	var count := 0
	for group in ["hazard", "damaging", "filmer", "interest", "obstacle", "pocket"]:
		count += get_tree().get_nodes_in_group(group).size()
	return count


func _check_overlay_data() -> void:
	for zone in ["supply_road", "perimeter", "sulfur_pits"]:
		var def := RouteDef.load_zone(zone)
		_check(def.rev_up_first == 8.0 and def.rev_up_restart == 4.0, zone + " rev-up is 8 s first, 4 s on a restart")
		_check(def.rev_up_lines.size() >= 3, zone + " has placeholder chat lines")
		var teaches_buttons := false
		for line in def.rev_up_lines:
			teaches_buttons = teaches_buttons or (line.contains("thumb button") and line.contains("Q"))
		_check(teaches_buttons, zone + " has a chat line that teaches the snap button")
	# Three blinks inside the rev-up, the last one fading, nothing before or after.
	var blinks := 0
	var was_on := false
	var late_alpha := 0.0
	for i in 1001:
		var p := i / 1000.0
		var a := RouteLock.text_alpha(p)
		if a > 0.0 and not was_on:
			blinks += 1
		was_on = a > 0.0
		if p < RouteLock.TEXT_START or p >= RouteLock.TEXT_END:
			late_alpha = maxf(late_alpha, a)
	_check(blinks == BLINK_COUNT, "ROUTE LOCKED blinks three times")
	_check(late_alpha == 0.0 and RouteLock.text_alpha(1.0) == 0.0, "the text is gone before the run starts")
	_check(RouteLock.text_alpha(0.99 * RouteLock.TEXT_END) < 0.2, "the last blink fades")


const BLINK_COUNT := 3


func _check_first_run() -> void:
	var seg := _segment({"zone": "supply_road", "seed": 7})
	await _frames(2)
	var run: Node = seg._run
	var def: RouteDef = run.route_def
	_check(run.rev_up_active and is_equal_approx(run.rev_up_length, 8.0), "a first run starts with an 8 s rev-up")
	_check(run.player.rev_up and run.run_timer.is_stopped(), "the timer is held and the player is restricted")
	var first_speed: float = run.player.speed
	_check(first_speed < 0.55 * run.player.base_speed, "the rig starts slow (about 40% of base speed)")

	var clean := true
	var timer_held := true
	var frames := roundi(8.0 * 60.0) - 6
	for i in frames:
		await get_tree().physics_frame
		clean = clean and _hostile_count() == 0 and run.get_node("Spawner").get_child_count() == 0
		timer_held = timer_held and run.elapsed == 0.0 and run.run_timer.is_stopped()
	_check(clean, "nothing hostile exists during the rev-up")
	_check(timer_held, "the run timer has not moved during the rev-up")
	_check(run.player.speed > first_speed + 5.0, "speed eases up during the rev-up")
	_check(run.rev_up_active, "the rev-up is still on just before 8 s")

	# Steering works in the rev-up.
	var lane_before: int = run.player.lane
	Input.action_press(&"turnRight")
	await _frames(2)
	Input.action_release(&"turnRight")
	_check(run.player.lane == lane_before + 1, "the player can steer during the rev-up")

	await _frames(20)
	_check(not run.rev_up_active and not run.player.rev_up, "the rev-up ends after 8 s")
	_check(not run.run_timer.is_stopped() and run.run_timer.time_left > def.duration - 1.0, "the timer starts when the rev-up ends")
	await _frames(60)
	_check(run.elapsed > 0.5, "the run clock runs after the rev-up")
	_check(run.player.speed > 0.9 * run.player.base_speed, "speed has reached the base speed")
	await _frames(240)
	_check(not run.get_node("Spawner").spawn_log.is_empty(), "spawning starts after the rev-up")
	seg.free()


func _check_restart() -> void:
	var seg := _segment({"zone": "supply_road", "seed": 7})
	await _frames(2)
	var old: Node = seg._run
	var key := InputEventKey.new()
	key.keycode = KEY_R
	key.pressed = true
	seg._unhandled_input(key)
	await _frames(2)
	var run: Node = seg._run
	_check(run != old and run.rev_up_active and is_equal_approx(run.rev_up_length, 4.0),
		"a restart uses the shorter 4 s rev-up")
	await _frames(roundi(3.5 * 60.0))
	_check(run.rev_up_active and run.run_timer.is_stopped() and run.elapsed == 0.0,
		"the restart's timer is held until its rev-up ends")
	await _frames(60)
	_check(not run.rev_up_active and not run.run_timer.is_stopped(), "the restart's run begins after 4 s")
	seg.free()


func _check_start_t() -> void:
	var seg := _segment({"zone": "supply_road", "seed": 7, "start_t": 0.25})
	await _frames(2)
	var run: Node = seg._run
	_check(not run.rev_up_active and not run.player.rev_up, "a debug start_t above 0 skips the rev-up")
	_check(not run.run_timer.is_stopped() and run.elapsed > 0.0, "and the run clock starts at once")
	seg.free()


func _check_bump() -> void:
	var seg := _segment({"zone": "supply_road", "seed": 7, "start_t": 0.25})
	await _frames(2)
	var run: Node = seg._run
	var player = run.player
	_bumps.clear()
	player.edge_bumped.connect(func(side: int) -> void: _bumps.append(side))
	player.lane = 0
	player.position.x = player.lane_x(0)
	var x_before: float = player.position.x
	var speed_before: float = player.speed
	player._bump(-1)
	_check(_bumps == [-1] and player.position.x > x_before and player.speed < speed_before,
		"steering into the left edge shoves the rig back and slows it")
	_check(run._shake > 0.0, "the bump shakes the camera")
	player._bump(-1)
	_check(_bumps.size() == 1, "at most one bump every 0.5 s")
	await _frames(35)
	player._bump(1)
	_check(_bumps.size() == 2 and _bumps[1] == 1, "a bump works again after 0.5 s")

	# Never during the rev-up.
	var fresh := _segment({"zone": "supply_road", "seed": 7})
	await _frames(2)
	var rev_player = fresh._run.player
	var count := [0]
	rev_player.edge_bumped.connect(func(_s: int) -> void: count[0] += 1)
	rev_player._bump(-1)
	_check(count[0] == 0, "no edge bump during the rev-up")

	# The overlay stays off the lanes: the X's sit outside the five lanes, the text in the sky.
	var lock: RouteLock = run._lock
	var edge: float = GameState.lane_count * GameState.lane_width * 0.5
	var outside := true
	var xs := RouteLock.shoulder_xs()
	for x in xs:
		outside = outside and absf(x) > edge
	_check(outside and xs.size() > 0, "the shoulder X's are all outside the lanes")
	_check(RouteLock.TEXT_UP > 5.0, "the ROUTE LOCKED text floats above the road")
	lock.set_color(Color(1.0, 0.3, 0.2))
	_check(lock.x_material.get_shader_parameter("lock_color") == Color(1.0, 0.3, 0.2), "the lock colour is a parameter")
	fresh.free()
	seg.free()
