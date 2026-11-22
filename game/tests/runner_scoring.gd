extends Node
## Ticket 014: grazes, the slow-motion tiers, the shutter, and film fatigue.
## Run with --fixed-fps 60 (tools/run_tests.ps1 does it for runner_*).

const RUN := preload("res://minigames/runner/run.tscn")

var _failures := 0


func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		_failures += 1


func _ready() -> void:
	_start.call_deferred()


func _start() -> void:
	_check_grazes()
	_check_director()
	_check_fatigue()
	_check_shutter_and_run()
	Engine.time_scale = 1.0
	print("runner scoring: %d failures" % _failures)
	get_tree().quit(1 if _failures else 0)


## A run that does nothing by itself: the car stands still and the test moves things past it.
func _inert_run() -> Node:
	var run: Node = RUN.instantiate()
	run.skip_rev_up = true
	run.rng = RandomNumberGenerator.new()
	run.rng.seed = 5
	add_child(run)
	run.set_physics_process(false)
	run.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
	run.player.set_physics_process(false)
	return run


func _hazard(run: Node, overhead: bool) -> Hazard:
	var h := Hazard.new()
	h.overhead = overhead
	run.add_child(h)
	h.set_physics_process(false)
	return h


## Moves `node` from 20 m ahead of the car to 4 m behind it in 2 m steps, ticking the tracker.
func _pass(run: Node, node: Node3D, x: float, y: float) -> void:
	var z0: float = run.player.global_position.z
	var z := z0 - 20.0
	while z < z0 + 4.0:
		node.global_position = Vector3(x, y, z)
		run.grazes.tick(0.05)
		z += 2.0


func _wait(run: Node, seconds: float) -> void:
	run.grazes.tick(seconds)


func _grazes_of(run: Node, x: float, y: float, overhead := false) -> Array[Dictionary]:
	var got: Array[Dictionary] = []
	var cb := func(info: Dictionary) -> void: got.append(info)
	run.grazes.grazed.connect(cb)
	var h := _hazard(run, overhead)
	_pass(run, h, x, y)
	run.grazes.grazed.disconnect(cb)
	h.free()
	return got


func _check_grazes() -> void:
	var run := _inert_run()
	var car_x: float = run.player.global_position.x
	var edge := 1.2 + 0.9   # the car's half width plus a shot's radius: the shot touches at this x
	_wait(run, 5.0)
	var near := _grazes_of(run, car_x + edge + 1.0, 0.6)
	_wait(run, 5.0)
	var far := _grazes_of(run, car_x + edge + 1.15, 0.6)
	_wait(run, 5.0)
	var wide := _grazes_of(run, car_x + edge + 1.4, 0.6)
	_wait(run, 5.0)
	var hit := _grazes_of(run, car_x + 0.5, 0.6)
	_wait(run, 5.0)
	_check(near.size() == 1 and far.size() == 1, "a shot passing at 1 m and one at 1.15 m each graze exactly once")
	_check(near.size() == 1 and far.size() == 1 and near[0].followers > far[0].followers,
		"the closer pass (1 m) pays more than the 1.15 m pass")
	_check(wide.is_empty(), "a shot passing at 1.4 m does not graze")
	_check(hit.is_empty(), "a shot that hits the car does not graze")
	var over := _grazes_of(run, car_x + edge + 0.3, 0.6, true)
	_check(over.is_empty(), "an overhead shot never grazes, however close")

	# An obstacle passing close counts too.
	_wait(run, 5.0)
	var rock := FilmTarget.new()
	rock.flat = false
	run.add_child(rock)
	rock.set_physics_process(false)
	var rocks: Array[Dictionary] = []
	var rock_cb := func(info: Dictionary) -> void: rocks.append(info)
	run.grazes.grazed.connect(rock_cb)
	_pass(run, rock, car_x + 1.25 + 1.2 + 0.5, 1.25)
	run.grazes.grazed.disconnect(rock_cb)
	_check(rocks.size() == 1 and rocks[0].kind == "car", "an obstacle passing 0.5 m off the car grazes")
	rock.free()

	# Slow motion does not inflate the pay: same gap, same followers.
	_wait(run, 5.0)
	var normal := _grazes_of(run, car_x + edge + 0.5, 0.6)
	_wait(run, 5.0)
	run.director.trigger_close_call()
	Engine.time_scale = run.director.scale()
	var slowed := _grazes_of(run, car_x + edge + 0.5, 0.6)
	var slow_scale := Engine.time_scale
	Engine.time_scale = 1.0
	_check(slow_scale < 0.5, "(the close call is slowing the world for that graze)")
	_check(normal.size() == 1 and slowed.size() == 1 and is_equal_approx(normal[0].followers, slowed[0].followers),
		"a graze in slow motion pays the same as at full speed")
	_check(normal.size() == 1 and is_equal_approx(GrazeTracker.pay(0.5, GrazeTracker.CAR_LIMIT, 1), normal[0].followers),
		"the pay depends on the gap and the chain only")

	# The chain: grazes within 2 s link and raise the pay, capped at x3.
	_wait(run, 5.0)
	var a := _grazes_of(run, car_x + edge + 0.8, 0.6)
	_wait(run, 0.5)
	var b := _grazes_of(run, car_x + edge + 0.8, 0.6)
	_check(a.size() == 1 and b.size() == 1 and a[0].chain == 1 and b[0].chain == 2 and b[0].followers > a[0].followers,
		"grazes within 2 s build a chain that raises the pay")
	_wait(run, 3.0)
	var c := _grazes_of(run, car_x + edge + 0.8, 0.6)
	_check(c.size() == 1 and c[0].chain == 1, "the chain resets after 2 s")
	_check(is_equal_approx(GrazeTracker.chain_mult(100), GrazeTracker.CHAIN_CAP), "the chain multiplier is capped")

	# A duck threat over a ducked filmer grazes; finding the filmer standing is a hit.
	_wait(run, 5.0)
	var duck_hits: Array[Dictionary] = []
	var duck_cb := func(info: Dictionary) -> void: duck_hits.append(info)
	run.grazes.grazed.connect(duck_cb)
	var laser := Laser.new()
	run.add_child(laser)
	laser.set_physics_process(false)
	run.player.ducking = false
	_pass(run, laser, car_x, 1.62)
	_check(duck_hits.is_empty(), "a laser that finds the filmer standing is a hit, not a graze")
	_wait(run, 5.0)
	laser.free()
	laser = Laser.new()
	run.add_child(laser)
	laser.set_physics_process(false)
	run.player.ducking = true
	run.player.get_node("StreamHit").position.y = 0.9
	_pass(run, laser, car_x, 1.62)
	run.grazes.grazed.disconnect(duck_cb)
	_check(duck_hits.size() == 1 and duck_hits[0].kind == "duck", "a laser passing over a ducked filmer grazes")
	laser.free()
	run.player.ducking = false

	# Grazes are exempt from fatigue: a worn-out type does not touch their pay.
	_wait(run, 5.0)
	for i in 10:
		run.fatigue.add_snap("debris")
	var before: float = run.followers
	var paid := _grazes_of(run, car_x + edge + 0.5, 0.6)
	_check(paid.size() == 1 and is_equal_approx(run.followers - before, paid[0].followers * run.route_def.follower_mult),
		"grazes are not fatigued")
	run.free()


func _check_director() -> void:
	var d := TimeDirector.new()
	_check(d.scale() == 1.0 and d.active_tier() == 0, "slow motion starts off")
	_check(d.trigger_close_call(), "a close call starts")
	_check(is_equal_approx(d.scale(), TimeDirector.CLOSE_SCALE) and d.active_tier() == 1, "a close call runs at about 30%")
	# Tier 2 on top: the slowest wins, they do not multiply.
	for i in 20:
		d.step(0.01, true)   # 0.2 s: still inside the close call's hold
	var aim_only := d.aim_scale()
	_check(aim_only < 1.0 and aim_only > TimeDirector.AIM_SCALE, "the aim slow-down is easing in")
	_check(is_equal_approx(d.scale(), TimeDirector.CLOSE_SCALE), "tiers never stack: the close call alone sets the speed")
	_check(d.scale() > TimeDirector.CLOSE_SCALE * aim_only, "(and it is not their product)")
	for i in 40:
		d.step(0.01, true)   # on past the close call
	_check(d.close_call_scale() == 1.0 and d.active_tier() == 2, "after the close call, the aim tier is the one in charge")
	# The close call's cooldown holds for 2 s from its start.
	_check(not d.trigger_close_call(), "no second close call during the cooldown")
	for i in 100:
		d.step(0.01, true)
	_check(not d.trigger_close_call(), "still cooling down at about 1.6 s")
	for i in 50:
		d.step(0.01, false)
	_check(d.trigger_close_call(), "a close call is possible again after 2 s")
	# Aim slow-down: reaches about 70%, lasts at most 1.5 s, then waits for the aim to leave.
	var e := TimeDirector.new()
	for i in 100:
		e.step(0.01, true)
	_check(is_equal_approx(e.scale(), TimeDirector.AIM_SCALE), "aiming at a big subject eases to about 70% speed")
	_check(e.push_in() > 0.99, "and pushes the camera in")
	for i in 100:
		e.step(0.01, true)   # 2 s in all
	_check(e.scale() > 0.99, "the aim slow-down lets go after 1.5 s even while the aim stays")
	e.step(0.5, false)
	for i in 100:
		e.step(0.01, true)
	_check(e.scale() < 0.75, "and works again once the aim has left and come back")
	var f := TimeDirector.new()
	f.finale_scale = 0.2
	_check(f.active_tier() == 3 and is_equal_approx(f.scale(), 0.2), "the finale tier is a hook: set finale_scale and it holds")


func _check_fatigue() -> void:
	var f := FilmFatigue.new()
	_check(f.factor("drone") == 1.0 and not f.seen_it("drone"), "a fresh type pays in full")
	for i in 480:
		f.step(1.0 / 60.0, "drone")
	_check(absf(f.factor("drone") - 0.4) < 0.01, "after 8 s of filming a type it pays about 40%")
	_check(f.seen_it("drone"), "and the reticle says SEEN IT")
	_check(f.factor("kill") == 1.0, "another type is still fresh")
	for i in 1200:
		f.step(1.0 / 60.0, "drone")
	_check(is_equal_approx(f.factor("drone"), FilmFatigue.FLOOR), "a type never pays below 25%")
	for i in 600:
		f.step(1.0 / 60.0, "kill")   # 10 s filming something else
	_check(f.factor("drone") > FilmFatigue.FLOOR + 0.05 and f.factor("drone") < 0.9,
		"it recovers while the player films other things")
	for i in 600:
		f.step(1.0 / 60.0, "")       # 10 s more: 20 s in all
	_check(f.factor("drone") > 0.999 and not f.seen_it("drone"), "and is fully fresh after 20 s of not filming it")
	var g := FilmFatigue.new()
	g.add_snap("debris")
	_check(g.factor("debris") < 1.0, "a snap tires its type too")


func _check_shutter_and_run() -> void:
	var run := _inert_run()
	run.run_active = true
	run.shutter()
	_check(run.shutter_frames_left == 3 and run.SHUTTER_FRAMES == 3, "a snap starts a 3-frame freeze")
	_check(run._flash.color.a > 0.5, "and a white flash")
	var frozen := true
	for i in 3:
		run._process(0.0)
		frozen = frozen and Engine.time_scale < 0.01
	_check(frozen, "the world is frozen for those 3 frames")
	run._process(0.0)
	_check(is_equal_approx(Engine.time_scale, 1.0) and run.shutter_frames_left == 0,
		"and then it goes straight back to full speed")
	run.director.trigger_close_call()
	run._process(0.0)
	_check(Engine.time_scale < 0.5, "a close call slows the world")
	run.free()
	_check(is_equal_approx(Engine.time_scale, 1.0) and is_equal_approx(AudioServer.playback_speed_scale, 1.0),
		"leaving the run restores the clock and the sound's pitch")
