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
