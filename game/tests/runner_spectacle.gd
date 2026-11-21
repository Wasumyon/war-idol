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
