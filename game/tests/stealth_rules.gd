extends Node
## Run with --headless --path game res://tests/stealth_rules.tscn. Must print 0 failures.
## The movement and recovery rules of ticket 006 (docs/stealth_spec.md §3, §6): sprint and
## stamina, automatic crouch, sprint-only footsteps, status marks, hearts, crisis fade and
## sleepers, on the stealth test map with synthetic input.

const STEALTH := preload("res://minigames/stealth/stealth.tscn")
const Zone := preload("res://minigames/stealth/maps/zone.gd")

var _failures := 0
var _s: Node


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	get_tree().create_timer(300.0).timeout.connect(func() -> void:
		print("stealth rules: timed out")
		get_tree().quit(2))
	_s = STEALTH.instantiate()
	_s.begin({"map": "test_map"})
	add_child(_s)
	await _frames(20)
	_guards_run(false)
	await _footsteps()
	await _stamina()
	await _crouch()
	await _marks()
	await _hearts()
	await _crisis()
	await _sleeper()
	print("stealth rules: %d failures" % _failures)
	get_tree().quit(1 if _failures else 0)


func _footsteps() -> void:
	var p: CharacterBody3D = _s.player
	var g: CharacterBody3D = _s.map.get_node("Guards/NorthRoom")
	await _place(Vector3(-14, 0, 10))
	_steer(Vector3(1, 0, 0))
	await _frames(20)
	_check(p.is_moving() and not p.sprinting and p.footstep_radius() == 0.0,
		"walking makes no footstep noise")
	Input.action_press(&"stealth_sprint")
	await _frames(5)
	_check(p.sprinting and p.footstep_radius() == p.sprint_noise_radius,
		"sprinting does (%.1f m)" % p.footstep_radius())
	_steer(Vector3.ZERO)
	Input.action_release(&"stealth_sprint")
	await _frames(20)

	# A guard 3 m away, back turned: deaf to a walk, hears a sprint.
	g.global_position = Vector3(-14, 0, 7)
	g.rotation.y = 0.0
	await _place(Vector3(-15.5, 0, 10))
	_steer(Vector3(1, 0, 0))
	await _frames(10)
	_check(not g.can_hear(p), "a guard close by does not hear him walk")
	Input.action_press(&"stealth_sprint")
	await _frames(3)
	_check(g.can_hear(p), "he hears him sprint")
	_steer(Vector3.ZERO)
	Input.action_release(&"stealth_sprint")
	g.reset_to_patrol()
	await _frames(20)


func _stamina() -> void:
	var p: CharacterBody3D = _s.player
	await _place(Vector3(-17, 0, 13))
	p.stamina = p.stamina_max
	# Sprint up and down the start room, staying out of cover.
	Input.action_press(&"stealth_sprint")
	_steer(Vector3(1, 0, 0))
	await _frames(60)
	_check(absf(p.stamina - (p.stamina_max - 1.0)) < 0.1,
		"one second of sprint drains one second of stamina (%.2f left)" % p.stamina)
	_steer(Vector3(-1, 0, 0))
	p.stamina = 0.25  # the room is too small to run the bar dry from full
	await _frames(30)
	_check(p.exhausted and not p.sprinting and p.stamina < 0.5,
		"an empty bar drops him to a walk (%.2f, refilling)" % p.stamina)
	var speed := Vector2(p.velocity.x, p.velocity.z).length()
	_check(absf(speed - p.walk_speed) < 0.3, "at walking speed (%.1f m/s)" % speed)
	var before: float = p.stamina
	await _frames(30)
	_check(absf(p.stamina - before - p.stamina_refill_walk * 0.5) < 0.1,
		"walking refills it (%.2f to %.2f)" % [before, p.stamina])
	_steer(Vector3.ZERO)
	Input.action_release(&"stealth_sprint")
	await _frames(10)
	p.stamina = 0.5
	before = p.stamina
	await _frames(30)
	_check(absf(p.stamina - before - p.stamina_refill_rest * 0.5) < 0.1,
		"standing still refills it faster (%.2f to %.2f)" % [before, p.stamina])
	await _frames(60)
	_check(p.stamina == p.stamina_max and not p.exhausted, "until the bar is full and he can sprint again")
	var bar: ColorRect = _s.get_node("Overlay/Stamina/Fill")
	_check(is_equal_approx(bar.size.x, _s.get_node("Overlay/Stamina").size.x),
		"the HUD bar shows a full bar")


func _crouch() -> void:
	var p: CharacterBody3D = _s.player
	# The crate at the start: x -12.5..-11.5, z 7..9.
	await _place(Vector3(-13.0, 0, 8))
	await _frames(2)
	_check(p.crouched, "standing beside low cover crouches him")
	Input.action_press(&"stealth_sprint")
	_steer(Vector3(0, 0, 1))
	await _frames(5)
	_check(not p.sprinting and p.footstep_radius() == 0.0, "he can't sprint while crouched")
	_steer(Vector3.ZERO)
	Input.action_release(&"stealth_sprint")
	await _place(Vector3(-14.5, 0, 8))
	await _frames(2)
	_check(not p.crouched, "a step away from it he stands")

	var bush: Node3D = Zone.new()
	bush.size = Vector3(2, 1.2, 2)
	bush.crouch_here = true
	_s.map.add_child(bush)
	bush.global_position = Vector3(-15, 0, 12)
	await _place(Vector3(-15, 0, 12))
	await _frames(2)
	_check(p.crouched, "inside a zone marked crouch_here (a bush) he crouches")
	bush.crouch_here = false
	await _frames(2)
	_check(not p.crouched, "in an ordinary patch he does not")
	bush.queue_free()
	await _frames(2)


func _marks() -> void:
	var g: CharacterBody3D = _s.map.get_node("Guards/EastSentry")
	g._set_state(g.State.PATROL)
	g.meter = 0.0
	g.redraw()
	_check(g._mark.text == "" and not g._bar_back.visible and not g._triangle.visible,
		"a relaxed guard shows no mark")
	g.hear_noise(g.global_position + Vector3(2, 0, 0))
	g.redraw()
	_check(g._mark.text == "?" and g._bar_back.visible, "a suspicious one shows ? with its bar")
	var w1: float = g._bar_fill_mesh.size.x
	g.meter = 0.8
	g.redraw()
	_check(g._bar_fill_mesh.size.x > w1 * 1.5, "the bar fills with his meter")
	g.enter_alarm()
	g.redraw()
	_check(g._mark.text == "!" and g._triangle.visible and not g._bar_back.visible,
		"an alarmed one shows ! in a triangle")
	_s.overlay_mode = _s.OverlayMode.ALWAYS
	g.redraw()
	_check(g._mark.visible, "marks show with cones always on")
	_s.overlay_mode = _s.OverlayMode.AIM_ONLY
	g.redraw()
	_check(not g._mark.visible and not g._triangle.visible, "aim_only hides them in real time")
	_s.set_overlay_view(true)
	_check(g._mark.visible and g._triangle.visible, "and Q shows them")
	_s.set_overlay_view(false)
	_guards_run(false)
	_s.overlay_mode = _s.OverlayMode.FACING
	g.reset_to_patrol()

	# Yellow linger: suspicious, nothing more heard or seen, the meter holds, then drains.
	g.hear_noise(g.global_position)
	var held: float = g.meter
	for i in int((g.yellow_linger - 0.5) * 60):
		g._sense(1.0 / 60.0)
	_check(g.state == g.State.SUSPICIOUS and g.meter == held,
		"a suspicious guard holds his meter for yellow_linger (%.1f s)" % g.yellow_linger)
	for i in 60:
		g._sense(1.0 / 60.0)
	_check(g.meter < held, "then it drains (%.2f to %.2f)" % [held, g.meter])
	g.reset_to_patrol()


func _hearts() -> void:
	var p: CharacterBody3D = _s.player
	var g: CharacterBody3D = _s.map.get_node("Guards/EastSentry")
	await _place(Vector3(-17, 0, 13))
	_check(_s.hearts == 3 and _s.max_hearts == 3, "he starts with three hearts")
	var catches: int = _s.catches
	_s.catch_player(g)
	_check(_s.hearts == 2, "a contact takes exactly one heart")
	_check(_s.invulnerable_left > 0.0 and g._paused > 0.0,
		"then he is invulnerable and the guard stands off")
	_s.catch_player(g)
	_check(not _s.damage_player() and _s.hearts == 2,
		"a second contact inside the invulnerability takes none")
	await _frames(int(_s.invulnerable_time * 60) + 5)
	_check(_s.invulnerable_left == 0.0 and p.get_node("Visual").visible,
		"the invulnerability runs out and he stops blinking")
	_check(_s.damage_player() and _s.hearts == 1, "damage_player() takes one after it")
	await _frames(int(_s.invulnerable_time * 60) + 5)
	var at: Vector3 = p.global_position
	_s.damage_player()
	await _frames(3)
	_check(_s.hearts == _s.max_hearts and _s.catches == catches + 1,
		"at zero hearts he is caught and his hearts refill")
	_check(p.global_position.distance_to(_s._checkpoint_pos) < 0.2 and at.distance_to(p.global_position) > 1.0,
		"and he is back at the checkpoint")
	var pips: HBoxContainer = _s.get_node("Overlay/Hearts")
	_check(pips.get_child_count() == 3 and pips.get_child(2).color == _s.HEART_COLOR,
		"the HUD shows three full hearts")


func _crisis() -> void:
	var g: CharacterBody3D = _s.map.get_node("Guards/EastSentry")
	_s.crisis_level = 2
	_s.crisis_fade = 0.0
	_s.crisis_fade_time = 1.0
	g._set_state(g.State.SEARCHING)
	await _frames(90)
	_check(_s.crisis_level == 2, "crisis does not fade while a guard is searching")
	g._set_state(g.State.PATROL)
	await _frames(70)
	_check(_s.crisis_level == 1, "then it drops a level after the fade time")
	_s.damage_player()  # a catch neither stops nor restarts the fade
	await _frames(60)
	_check(_s.crisis_level == 0, "and on to zero with no alarm (%d)" % _s.crisis_level)
	_s.crisis_level = 1
	await _frames(30)
	_s.raise_alarm(Vector3(-17, 0, 13), g)
	_check(_s.crisis_level == 2 and _s.crisis_fade == 0.0, "a new alarm raises it and stops the fade")
	for guard in _s.map.guards:
		guard.reset_to_patrol()
	_s.alarm_active = false
	_s.crisis_level = 0
	_s.crisis_fade_time = 45.0
	_s.hearts = _s.max_hearts
	_s.invulnerable_left = 0.0


func _sleeper() -> void:
	var p: CharacterBody3D = _s.player
	var z: CharacterBody3D = _s.map.get_node("Guards/Sleeper")
	var home := z.global_position
	var yaw := z.global_rotation.y
	_check(z.asleep and z._mark.text == "z", "the sleeper starts asleep with a z over him")
	await _place(Vector3(14, 0, -7.5))
	_check(not z.can_see(p), "he sees nothing")
	z.redraw()
	_check(z._cone_mesh.get_surface_count() == 0, "and has no cone or facing marker")
	z.enter_alarm()
	_check(z.asleep and z.state == z.State.PATROL, "he sleeps through the area alarm")

	await _place(Vector3(-17, 0, 13))
	z.yellow_linger = 1.0  # shorter, to keep the test quick
	z.suspicious_look_time = 1.0
	z.set_physics_process(true)
	var center := Vector3(11, 0, -7)
	_s.emit_noise(center, 6.0)
	await _frames(40)
	_check(not z.asleep and z.is_woken() and z.state == z.State.SUSPICIOUS,
		"a noise wakes him and he investigates")
	var reached := false
	for i in 600:
		await get_tree().physics_frame
		reached = reached or z.global_position.distance_to(center) < 1.5
		if reached and z.state == z.State.PATROL:
			break
	_check(reached and z.state == z.State.PATROL, "he walks to the noise, then his search ends")
	var back := false
	for i in 600:
		await get_tree().physics_frame
		if z.global_position.distance_to(home) < 0.4 \
				and absf(wrapf(z.rotation.y - yaw, -PI, PI)) < 0.05:
			back = true
			break
	_check(back, "he goes back to where he slept and faces the way he lay")
	await _frames(120)
	_check(z.global_position.distance_to(home) < 0.4 and not z.asleep and z._mark.text == "",
		"and stands there awake, without starting a patrol")
	_check(z.sight_length() == z.woken_cone_length, "with the short cone (%.1f m)" % z.sight_length())
	await _place(home + Vector3(0, 0, 4))
	_check(z.can_see(p), "he sees 4 m ahead")
	await _place(home + Vector3(0, 0, 6.5))
	_check(not z.can_see(p), "but not 6.5 m")
	await _place(Vector3(-17, 0, 13))
	z.reset_to_patrol()
	_check(not z.asleep and z.is_woken(), "he never sleeps again, even after a catch resets the map")
	z.set_physics_process(false)


# --- helpers ---

func _guards_run(on: bool) -> void:
	for guard in _s.map.guards:
		guard.set_physics_process(on)


func _place(pos: Vector3) -> void:
	_s.player.teleport(pos)
	await _frames(2)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


## Holds the movement keys that head along a world direction, whatever the camera's yaw.
func _steer(world_dir: Vector3) -> void:
	var local := world_dir.rotated(Vector3.UP, -_s.get_node("CameraRig").yaw())
	for pair: Array in [[&"stealth_right", local.x], [&"stealth_left", -local.x],
			[&"stealth_down", local.z], [&"stealth_up", -local.z]]:
		if pair[1] > 0.01:
			Input.action_press(pair[0], minf(pair[1], 1.0))
		else:
			Input.action_release(pair[0])


func _check(ok: bool, what: String) -> bool:
	if not ok:
		_failures += 1
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	return ok
