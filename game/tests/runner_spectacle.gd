extends Node
## Ticket 011: the runner's off-lane spectacle (kills in frame, battles by intensity, shoulder
## sweeps, the off-screen cue). Seeded sim runs on every route. Run with --fixed-fps 60.

const HARNESS := preload("res://tests/runner_sim_harness.gd")
const SEEDS := [1234, 99, 20261119]
const ROUTES := "res://minigames/runner/routes/"
const BOOST_SPEED := 44.0

var _failures := 0
var _defs: Array[RouteDef] = []
var _harness: Node


func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		_failures += 1


func _ready() -> void:
	_harness = HARNESS.new()
	add_child(_harness)
	var files := DirAccess.get_files_at(ROUTES)
	files.sort()
	for file in files:
		if file.ends_with(".tres"):
			_defs.append(load(ROUTES + file) as RouteDef)
	_check(_defs.size() >= 3, "all route files load")
	await _check_kill_angles()
	await _check_battles_by_intensity()
	await _check_sweeps()
	await _check_cues()
	print("runner spectacle: %d failures" % _failures)
	get_tree().quit(1 if _failures else 0)


## Kills land 25-45 degrees off the road ahead, at base speed and at boost speed.
func _check_kill_angles() -> void:
	for speed in [HARNESS.SPEED, BOOST_SPEED]:
		var total := 0
		var good := 0
		for def in _defs:
			for seed in SEEDS:
				var seen := {}
				var angles: Array[float] = []
				var watch := func(player: Node3D, _spawner, _run) -> void:
					for n in get_tree().get_nodes_in_group("interest"):
						if n is Explosion and not seen.has(n.get_instance_id()):
							seen[n.get_instance_id()] = true
							angles.append(BattlePocket.angle_off_axis(player.global_position, n.global_position))
				await _harness.simulate(def, seed, def.duration, speed, watch)
				for a in angles:
					total += 1
					if a >= 25.0 and a <= 45.0:
						good += 1
				print("MEASURE kills %s seed %d speed %.0f: %s" % [def.zone_id, seed, speed, str(angles.map(func(a): return roundi(a)))])
		_check(total >= 20 and good >= 0.8 * total,
			"kills at speed %.0f: %d of %d land 25-45 deg off axis (need 80%%)" % [speed, good, total])


## Low-intensity stretches start battles more often than high-intensity ones.
func _check_battles_by_intensity() -> void:
	for def in _defs:
		var exposure := [0.0, 0.0] # seconds in low, high stretches (summed over seeds)
		var starts := [0, 0]
		for seed in SEEDS:
			var result: Dictionary = await _harness.simulate(def, seed, def.duration)
			for frame in roundi(def.duration * 60.0):
				var k := _stretch(def, (frame + 0.5) / 60.0)
				if k >= 0:
					exposure[k] += 1.0 / 60.0
			for t: float in result.cluster_times:
				var k := _stretch(def, t)
				if k >= 0:
					starts[k] += 1
		var low_rate: float = 60.0 * starts[0] / exposure[0]
		var high_rate: float = 60.0 * starts[1] / exposure[1]
		print("MEASURE battles %s: low %.2f/min (%d), high %.2f/min (%d)" % [def.zone_id, low_rate, starts[0], high_rate, starts[1]])
		_check(low_rate > high_rate, "%s: battles start more often in lulls (%.2f/min) than in busy stretches (%.2f/min)" % [def.zone_id, low_rate, high_rate])


## 0 = a lull (intensity 0.4 or less), 1 = busy (0.7 or more), -1 = in between.
func _stretch(def: RouteDef, seconds: float) -> int:
	var i := def.intensity.sample(clampf(seconds / def.duration, 0.0, 1.0)) if def.intensity != null else 1.0
	if i <= 0.4:
		return 0
	return 1 if i >= 0.7 else -1


## Shoulder sweeps: off the lanes, no threat, and the fighters in their path are destroyed.
func _check_sweeps() -> void:
	var lane_edge: float = absf(GameState.lane_x(GameState.lane_count - 1)) + GameState.lane_width * 0.5
	for def in _defs:
		_check(def.sweep_interval > 0.0 and def.sweep_x_min > lane_edge + 1.0,
			"%s: sweeps are on and start outside the lanes (x %.1f, lanes end at %.1f)" % [def.zone_id, def.sweep_x_min, lane_edge])
		# Sweep often, so a short run sees plenty.
		var busy_def: RouteDef = def.duplicate()
		busy_def.sweep_interval = 6.0
		var sweeps_seen := {}
		var stats := {"survivors": 0, "threats": 0, "kills": 0} # lambdas copy ints, so a dictionary
		var seen_ex := {}
		var warned := 0
		var watch := func(player: Node3D, spawner, _run) -> void:
			for sw in get_tree().get_nodes_in_group("sweep"):
				sweeps_seen[sw.get_instance_id()] = true
				# No threat: no hitbox, no damaging group, nothing on the lanes.
				for g in ["damaging", "hazard", "filmer", "interest"]:
					if sw.is_in_group(g):
						stats.threats += 1
				if not sw.find_children("*", "CollisionObject3D", true, false).is_empty():
					stats.threats += 1
				if sw.x_min <= lane_edge + 1.0 or absf(player.global_position.x) > lane_edge:
					stats.threats += 1
				for f in get_tree().get_nodes_in_group("fighter"):
					if f.is_queued_for_deletion():
						continue
					var d: float = f.global_position.z - sw.global_position.z
					if absf(d) < 0.5 and sw.covers_x(f.global_position.x):
						stats.survivors += 1
				for n in get_tree().get_nodes_in_group("interest"):
					if n is Explosion and not seen_ex.has(n.get_instance_id()):
						seen_ex[n.get_instance_id()] = true
						if absf(n.global_position.z - sw.global_position.z) < 4.0 and sw.covers_x(n.global_position.x):
							stats.kills += 1
		var result: Dictionary = {}
		for seed in SEEDS:
			sweeps_seen.clear()
			result = await _harness.simulate(busy_def, seed, busy_def.duration, HARNESS.SPEED, watch)
			warned += result.spawn_log.filter(func(e): return e.kind == "sweep").size()
		_check(warned >= 6, "%s: sweeps spawn (%d over three runs)" % [def.zone_id, warned])
		_check(stats.threats == 0, "%s: a sweep never hits the player or anything in the lanes (%d breaches)" % [def.zone_id, stats.threats])
		_check(stats.survivors == 0, "%s: no fighter survives the beam's path (%d did)" % [def.zone_id, stats.survivors])
		_check(stats.kills >= 3, "%s: sweeps leave kill explosions to film (%d)" % [def.zone_id, stats.kills])
		var off := def.duplicate()
		off.sweep_interval = 0.0
		var quiet: Dictionary = await _harness.simulate(off, SEEDS[0], 60.0)
		_check(quiet.spawn_log.filter(func(e): return e.kind == "sweep").is_empty(), "%s: sweep_interval 0 turns sweeps off" % def.zone_id)


## The off-screen cue: at most two at once, never over the lanes, and only for kills that are
## coming or tier-4 events that are off screen.
func _check_cues() -> void:
	var view := Vector2(960.0, 540.0)
	var alerts := VisorAlerts.new()
	add_child(alerts)
	var cam := Camera3D.new()
	cam.fov = 78.0
	add_child(cam)
	cam.global_position = Vector3(0.0, 2.0, 0.0)
	var lanes := VisorAlerts.lane_area(view)
	var worst := 0
	var overlaps := 0
	var shown_when_onscreen := 0
	var subjects_made: Array[Node3D] = []
	# Many events at once, on both sides, ahead and behind.
	for i in 8:
		var e := Explosion.new()
		add_child(e)
		e.global_position = Vector3((-1.0 if i % 2 == 0 else 1.0) * (40.0 + i * 6.0), 2.0, -10.0 + i * 3.0)
		subjects_made.append(e)
	var visible_one := Explosion.new()
	add_child(visible_one)
	visible_one.global_position = Vector3(0.0, 2.0, -60.0) # dead ahead: on screen
	for mouse in [Vector2(480, 270), Vector2(20, 230), Vector2(940, 300)]:
		var cues := alerts.compute_cues(cam, view, mouse, subjects_made)
		worst = maxi(worst, cues.size())
		for c in cues:
			if (c.rect as Rect2).intersects(lanes):
				overlaps += 1
			if (c.rect as Rect2).intersects(Rect2(mouse - Vector2(70, 50), Vector2(140, 100))):
				overlaps += 1
		var on_screen: Array[Node3D] = [visible_one]
		shown_when_onscreen += alerts.compute_cues(cam, view, mouse, on_screen).size()
	_check(worst == 2, "eight off-screen events show exactly two cues at most (%d)" % worst)
	_check(overlaps == 0, "no cue overlaps the lane area or the viewfinder (%d overlaps)" % overlaps)
	_check(shown_when_onscreen == 0, "an event that is on screen gets no cue")
	# Only kills that are coming: a fresh fighter (5 HP, not doomed) is not a subject.
	var f := Fighter.new()
	add_child(f)
	f.global_position = Vector3(50.0, 2.0, -10.0)
	var plain := alerts.cue_subjects().filter(func(n): return n == f)
	_check(plain.is_empty(), "a fighter that is not about to die gets no cue")
	f.doomed = true
	f.hp = 2
	_check(not alerts.cue_subjects().filter(func(n): return n == f).is_empty(), "a doomed fighter at 2 HP or less gets a cue")
	alerts.free()
	cam.free()
