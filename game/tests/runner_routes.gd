extends Node
## Data, wiring and replay checks. Run with --fixed-fps 60.

const CALENDAR := preload("res://calendar/calendar_data.gd")
const SEGMENT := preload("res://minigames/runner/runner_segment.tscn")
const RUN := preload("res://minigames/runner/run.tscn")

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
	var started := Time.get_ticks_msec()
	_check_data()
	_check_wiring()
	_check_bonuses()
	await _check_debug_runner()
	# Let startup and deferred frees finish before measuring fixed-frame replays.
	await get_tree().process_frame
	await get_tree().process_frame
	var first := await _replay(1234)
	var second := await _replay(1234)
	var different := await _replay(99)
	_check(not first.is_empty(), "600 frames produce a non-empty spawn log")
	_check(first == second, "seed 1234 replays the same 600-frame spawn log")
	_check(first != different, "seed 99 produces a different spawn log")
	var kinds := {}
	var valid_log := true
	for entry in first:
		kinds[entry.kind] = true
		valid_log = valid_log and entry.size() == 3 and entry.z is int
		if entry.kind in ["target", "emitter"]:
			valid_log = valid_log and entry.lane >= 0 and entry.lane < GameState.lane_count
		else:
			valid_log = valid_log and entry.lane == -1
	_check(valid_log, "spawn entries contain kind, lane and integer z")
	_check(kinds.has("battle") and kinds.has("laser")
		and (kinds.has("drone_hover") or kinds.has("drone_cross"))
		and (kinds.has("target") or kinds.has("emitter")), "replay covers ground, air, battles and lasers")
	print("runner routes runtime: %.3fs" % ((Time.get_ticks_msec() - started) / 1000.0))
	print("runner routes: %d failures" % _failures)
	get_tree().quit(1 if _failures else 0)


func _check_data() -> void:
	var zones := {}
	for entry: Dictionary in CALENDAR.SEGMENTS.values():
		var args: Dictionary = entry.get("args", {})
		if args.has("zone"):
			zones[str(args.zone)] = true
	_check(not zones.is_empty(), "calendar supplies runner zones")
	for zone: String in zones:
		var path := "res://minigames/runner/routes/%s.tres" % zone
		_check(ResourceLoader.exists(path), "%s has a zone file" % zone)
		var def := load(path) as RouteDef
		_check(def != null, "%s loads as RouteDef" % zone)
		if def == null:
			continue
		_check(def.zone_id == zone and not def.display_name.is_empty(), "%s has its identity" % zone)
		_check(def.sky_texture != null and def.far_texture != null, "%s has both textures" % zone)
		_check(def.duration > 0.0 and def.row_spacing > 0.0 and def.air_interval > 0.0
			and def.battle_interval > 0.0 and def.laser_interval > 0.0, "%s has positive intervals" % zone)
		_check(def.cluster_min <= def.cluster_max, "%s has ordered cluster counts" % zone)
		var valid_shots := not def.drone_shots.is_empty()
		for shot in def.drone_shots:
			valid_shots = valid_shots and shot in Drone.Shot.values() and float(def.drone_shots[shot]) > 0.0
		_check(valid_shots, "%s has valid shot types with positive weights" % zone)
		_check(def.tier in ["easy", "medium", "hard", "premium"]
			and def.follower_mult > 0.0 and def.money_mult > 0.0, "%s has tier and bonuses" % zone)
		_check_curve(def)


func _check_wiring() -> void:
	# Check every calendar runner entry through the unchanged begin contract.
	for entry: Dictionary in CALENDAR.SEGMENTS.values():
		if entry.get("source") != "res://minigames/runner/runner_segment.tscn":
			continue
		var seg: Node = SEGMENT.instantiate()
		seg.begin(entry.args)
		add_child(seg)
		_check(seg._run.route_def.zone_id == entry.args.zone, "calendar begin selects %s" % entry.args.zone)
		_check(seg._args.route == entry.args.route, "route difficulty is stored")
		_check(seg._run.route_def.tier == entry.args.route, "calendar route matches the stage tier")
		seg.free()
	for zone in ["unknown_zone", ""]:
		var seg: Node = SEGMENT.instantiate()
		seg.begin({"zone": zone})
		add_child(seg)
		_check(seg._run.route_def.zone_id == "supply_road", "unknown/missing zone falls back to supply_road")
		seg.free()

	var def := RouteDef.load_zone("supply_road").duplicate() as RouteDef
	def.duration = 5.0
	def.start_shields = 7
	def.flat_dark = Color(0.2, 0.3, 0.4)
	def.flat_light = Color(0.5, 0.6, 0.7)
	def.track_color = Color(0.1, 0.2, 0.3)
	def.sky_texture = GradientTexture2D.new()
	def.far_texture = GradientTexture2D.new()
	var run: Node = RUN.instantiate()
	run.route_def = def
	run.skip_rev_up = true
	run.rng = RandomNumberGenerator.new()
	run.rng.seed = 1234
	add_child(run)
	_check(is_equal_approx(run.run_timer.wait_time, 5.0)
		and is_equal_approx(run.run_timer.time_left, 5.0), "duration 5 reaches the live timer")
	_check(run.shields == 7, "starting shields come from the def")
	var spawner: Node = run.get_node("Spawner")
	_check(spawner.route_def == def and spawner.rng == run.rng, "spawner reads the run's def and generator")
	_check(run.get_node("Backdrop/Sky").material_override.albedo_texture == def.sky_texture
		and run.get_node("Backdrop/Far").material_override.albedo_texture == def.far_texture,
		"backdrop uses the def's textures")
	var material: ShaderMaterial = run.get_node("Ground").material_override
	_check(material.get_shader_parameter("flat_dark") == def.flat_dark
		and material.get_shader_parameter("flat_light") == def.flat_light
		and material.get_shader_parameter("track_color") == def.track_color, "ground uses the def's palette")
	# Standalone scene initializes its own def and RNG without modifying shared materials.
	var standalone: Node = RUN.instantiate()
	add_child(standalone)
	_check(standalone.route_def.zone_id == "supply_road" and standalone.rng != null,
		"standalone run initializes the default zone and generator")
	for path in ["Backdrop/Sky", "Backdrop/Far", "Ground"]:
		_check(run.get_node(path).material_override != standalone.get_node(path).material_override,
			"%s material belongs to its run" % path)
	_check(standalone.get_node("Backdrop/Sky").material_override.albedo_texture
		== standalone.route_def.sky_texture, "custom textures leave the default backdrop unchanged")
	standalone.free()
	run.free()

	var seeded: Node = SEGMENT.instantiate()
	seeded.begin({"zone": "supply_road", "seed": 1234})
	add_child(seeded)
	var state: int = seeded._run.rng.state
	seeded._run.rng.randf()
	seeded.restart()
	_check(seeded._run.rng.seed == 1234 and seeded._run.rng.state == state,
		"restart resets an explicit seed")
	seeded.free()
	var random: Node = SEGMENT.instantiate()
	random.begin({"zone": "supply_road"})
	add_child(random)
	var old_seed: int = random._run.rng.seed
	random.restart()
	_check(random._run.rng.seed != old_seed, "restart without a seed randomizes again")
	random.free()
	for start in [0.5, -1.0, 2.0]:
		var seg: Node = SEGMENT.instantiate()
		seg.begin({"zone": "perimeter", "start_t": start, "seed": 1234, "rev_up": false})
		add_child(seg)
		var expected: float = clampf(start, 0.0, 1.0) * seg._run.route_def.duration
		_check(is_equal_approx(seg._run.elapsed, expected)
			and is_equal_approx(seg._run.run_timer.time_left, seg._run.route_def.duration - expected),
			"start_t %.1f clamps and starts with the matching elapsed time and timer" % start)
		_check(is_equal_approx(seg._run.intensity(), seg._run.route_def.intensity.sample(clampf(start, 0.0, 1.0))),
			"start_t %.1f samples the matching intensity" % start)
		seg.free()
	def.intensity = null
	run = RUN.instantiate()
	run.route_def = def
	add_child(run)
	_check(is_equal_approx(run.intensity(), 1.0), "null curve preserves intensity 1.0")
	run.free()


func _check_curve(def: RouteDef) -> void:
	_check(def.intensity != null, def.zone_id + " has a pacing curve")
	if def.intensity == null:
		return
	var stretches: Array[float] = []
	var calm_seconds := 0.0
	for sample_index in 9000:
		var t := (sample_index + 0.5) / 9000.0
		if def.intensity.sample(t) <= 0.35:
			calm_seconds += def.duration / 9000.0
		elif calm_seconds > 0.0:
			stretches.append(calm_seconds)
			calm_seconds = 0.0
	if calm_seconds > 0.0:
		stretches.append(calm_seconds)
	var long_stretches := 0
	for seconds in stretches:
		if seconds >= 8.0:
			long_stretches += 1
	_check(long_stretches >= 2 and def.intensity.sample(0.35) <= 0.35
		and def.intensity.sample(0.70) <= 0.35,
		"%s has two >=8s calm stretches around 35%% and 70%%: %s" % [def.zone_id, str(stretches)])


func _check_bonuses() -> void:
	for zone in ["supply_road", "perimeter", "sulfur_pits"]:
		var run: Node = RUN.instantiate()
		run.set_script(FilmingRun)
		run.route_def = RouteDef.load_zone(zone)
		run.skip_rev_up = true
		run.rng = RandomNumberGenerator.new()
		run.rng.seed = 1234
		add_child(run)
		var subject := Subject.new()
		run.add_child(subject)
		subject.position = Vector3(0, 2, -50)
		run.subject = subject
		var def: RouteDef = run.route_def
		var bonus: float = {"easy": 1.0, "medium": 1.25, "hard": 1.6}[def.tier]
		_check(def.follower_mult == bonus and def.money_mult == bonus, zone + " has its specified tier bonuses")
		var mult: float = run._proximity_mult(subject)
		var expected_followers := def.follow_per_sec * subject.value * mult * 0.25 * bonus
		var predictor := RandomNumberGenerator.new()
		predictor.seed = 1234
		var expected_money := expected_followers * def.donation_rate * 0.25 * predictor.randf_range(0.5, 1.5) * bonus
		run._physics_process(0.25)
		_check(is_equal_approx(run.followers, expected_followers) and is_equal_approx(run.money, expected_money),
			zone + " filming and donations accrue with the stage bonuses")
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_XBUTTON1
		click.pressed = true
		Input.parse_input_event(click)
		Input.flush_buffered_events()
		run._physics_process(0.25)
		click.pressed = false
		Input.parse_input_event(click)
		Input.flush_buffered_events()
		# The second step films a type already tired by the first 0.25 s (film fatigue).
		var tired := 1.0 - (1.0 - FilmFatigue.FACTOR_TIRED) * 0.25 / FilmFatigue.TIRED_AFTER
		_check(is_equal_approx(run.followers, expected_followers * (1.0 + tired) + run.SNAP_BURST * mult * tired * bonus),
			zone + " a snap also earns the follower bonus")
		_check(run.points_label.text == "Followers: %d" % int(run.followers)
			and run.money_label.text == "$%d" % int(run.money), zone + " HUD shows the accrued totals")
		var segment := SEGMENT.instantiate()
		segment._run = run
		var result := {}
		segment.finished.connect(func(value: Dictionary) -> void: result.merge(value))
		run._end_run()
		segment.continue_run()
		_check(result.get("followers") == int(run.followers) and result.get("money") == int(run.money),
			zone + " finished result carries the HUD totals without another multiplier")
		segment.free()
		run.free()


func _check_debug_runner() -> void:
	# Isolate saves just as tunnel_from_main does; compare bytes as well as state.
	var original_path: String = GameState._save_path
	var save_path := OS.get_temp_dir().path_join("war-idol-runner-main-%d.save" % OS.get_process_id())
	GameState._save_path = save_path
	GameState.load_error = OK
	GameState.has_checkpoint = false
	GameState.debug_first_shot = false
	GameState.jump_to_day(2)
	var main: Node = load("res://main/main.tscn").instantiate()
	main.skip_title = true
	get_tree().root.add_child.call_deferred(main)
	var hub: Node = await main.shown
	_check(hub.name == &"Hub", "debug runner begins from the hub")
	var before := FileAccess.get_file_as_bytes(save_path)
	var state := [GameState.day, GameState.slot, GameState.money, GameState.followers,
		GameState.done_segments.duplicate(true)]
	var panel: Node = main.get_node("Debug")
	_check(panel._hotkeys.has(KEY_F7) and panel._runner_stage.item_count == 3,
		"debug panel discovers all stages and registers F7")
	# Exercise the registered F7 callback with the row's values.
	for index in panel._runner_stage.item_count:
		if panel._runner_stage.get_item_metadata(index) == "sulfur_pits":
			panel._runner_stage.select(index)
	panel._runner_seed.value = 99
	panel._runner_start.value = 0.5
	panel._hotkeys[KEY_F7].call()
	var seg: Node = await main.shown
	_check(main.current_id == "debug:runner" and seg._run.route_def.zone_id == "sulfur_pits"
		and seg._run.rng.seed == 99 and seg._run.start_t == 0.5, "F7 passes chosen stage, seed and start time")
	_check(seg._run._debug_label != null and seg._run._debug_label.text.contains("hard"),
		"debug runner HUD shows its stage, tier, time and intensity")
	main.debug_runner("supply_road", 1, 0.0)
	main.debug_skip()
	_check(main.current == seg, "runner launcher and calendar skip leave an active debug run alone")
	seg._run.followers = 1234
	seg._run.money = 567
	seg._run._end_run()
	seg.continue_run()
	var back: Node = await main.shown
	_check(back.name == &"Hub" and main.current_id == "", "debug runner returns to the hub")
	_check(state == [GameState.day, GameState.slot, GameState.money, GameState.followers,
		GameState.done_segments], "debug runner leaves calendar, stats and completed segments untouched")
	_check(before == FileAccess.get_file_as_bytes(save_path), "debug runner leaves save bytes untouched")
	main.debug_runner("supply_road", 0, 1.0)
	seg = await main.shown
	_check(not seg._args.has("seed") and not seg._run.run_active, "seed zero randomizes and start_t 1 ends immediately")
	seg.continue_run()
	await main.shown
	await get_tree().process_frame
	main.free()
	DirAccess.remove_absolute(save_path)
	GameState._save_path = original_path


func _replay(seed_value: int) -> Array[Dictionary]:
	# Each run starts at the same point in the frame. Only one segment is live,
	# since the existing runner finds players and battle groups through the tree.
	await get_tree().process_frame
	var seg: Node = SEGMENT.instantiate()
	seg.begin({"zone": "supply_road", "seed": seed_value, "rev_up": false})
	add_child(seg)
	for frame in 600:
		await get_tree().process_frame
	var log: Array[Dictionary] = seg._run.get_node("Spawner").spawn_log.duplicate(true)
	seg.free()
	return log
