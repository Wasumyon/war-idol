extends "res://tests/tunnel_test.gd"
## Ticket 012: chamber 1's acid puddle and the gentle slope into the first pool.
const CHAMBER := "res://minigames/tunnel/scenes/chambers/chamber_1.tscn"
const CHAMBER2 := "res://minigames/tunnel/scenes/chambers/chamber_2.tscn"

func _ready() -> void:
	run()

func put(x: float) -> void:
	await load_chamber(CHAMBER)
	p.global_position = Vector2(x, 0)
	var cam = sc.find_child("MainCamera", true, false)
	cam.global_position = p.global_position + Vector2(0, -130)
	cam.reset_smoothing()
	await wait(0.4)

func run() -> void:
	await start_segment()
	await put(20.0)
	var pool: AcidPool = sc.find_child("ShallowAcidPool", true, false)

	ok(pool.puddle_length > 0.0 and pool.left_slope_width > 0.0, "chamber 1's first pool has the puddle and the long slope")
	var left: float = pool.to_global(Vector2(pool._left_edge(), 0.0)).x
	var start: float = pool.to_global(Vector2(pool._left_edge() - pool.puddle_length, 0.0)).x
	ok(absf(left - 239.0) < 2.0 and absf(start - 149.0) < 2.0, "puddle runs x %d to %d, then the pool surface" % [start, left])

	# Walk from the start through the puddle, down the slope, to the entry stalk's edge.
	var warned := [false]
	pool.warning_started.connect(func() -> void: warned[0] = true)
	var puddle_seen := false
	var squelched := false
	var max_warn := false
	Input.action_press("ui_right")
	var t := 0.0
	while t < 8.0 and p.global_position.x < 540.0:
		await get_tree().physics_frame
		t += 1.0 / 60.0
		if pool._in_puddle(p.global_position): puddle_seen = true
		if pool._step_t == 0.0 and (pool._in_puddle(p.global_position) or pool._wading): squelched = true
		if pool.state != AcidPool.State.IDLE or pool._warning_mark.visible: max_warn = true
	release()
	ok(p.global_position.x >= 540.0 and not p.is_dead, "walks start -> puddle -> slope -> pool bottom (%.1f s)" % t)
	ok(puddle_seen and squelched, "stepping through the film squelches")
	ok(not max_warn and not warned[0], "no warning or mark from the start through the slope")

	# Standing still in the puddle and on the upper slope starts nothing.
	for x: float in [175.0, 215.0, 250.0]:
		await put(x)
		pool = sc.find_child("ShallowAcidPool", true, false)
		p.set_torch(true)
		await wait(5.0)
		ok(pool.state == AcidPool.State.IDLE and not pool._warning_mark.visible and not p.is_dead and m.lives == 3,
				"standing 5 s at x %d starts nothing" % int(x))

	# Walk down and back up without sticking.
	await put(170.0)
	Input.action_press("ui_right")
	await wait(1.4)
	var down_x := p.global_position.x
	release()
	Input.action_press("ui_left")
	var t2 := 0.0
	while t2 < 4.0 and p.global_position.x > 175.0:
		await get_tree().physics_frame
		t2 += 1.0 / 60.0
	release()
	ok(down_x > 300.0 and p.global_position.x <= 175.0 and p.is_on_floor(),
			"down the slope (to %d) and back up (%.1f s) without sticking" % [int(down_x), t2])

	# Hurry across.
	await put(150.0)
	Input.action_press("ui_right")
	Input.action_press("sprint")
	await wait(1.0)
	release()
	ok(p.global_position.x > 420.0 and not p.is_dead, "hurry works across the slope (x %d)" % int(p.global_position.x))

	# The entry worm behaves as before.
	await put(589.0)
	pool = sc.find_child("ShallowAcidPool", true, false)
	await wait(1.0)
	ok(pool.state == AcidPool.State.WARN and pool._warning_mark.visible, "standing at the entry stalk still warns")

	# Chamber 2's pool keeps today's shape.
	await load_chamber(CHAMBER2)
	var pool2: AcidPool = sc.find_child("ShallowAcidPool", true, false)
	ok(pool2.left_slope_width == 0.0 and pool2.puddle_length == 0.0
			and is_equal_approx(pool2._left_edge(), -pool2.half_width - pool2.entry_extension),
			"chamber 2's pool is unchanged")
	finish()
