extends Node
## Full-duration spawn safety checks and balance measurements, at --fixed-fps 60.

const HARNESS := preload("res://tests/runner_sim_harness.gd")
const SEEDS := [1234, 99, 20261119]
const KINDS := ["target", "emitter", "drone_cross", "drone_hover", "battle", "laser"]
const ROUTES := "res://minigames/runner/routes/"

var _failures := 0


func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		_failures += 1


func _ready() -> void:
	var started := Time.get_ticks_msec()
	var harness := HARNESS.new()
	add_child(harness)
	var files := DirAccess.get_files_at(ROUTES)
	files.sort()
	var zones := 0
	for file in files:
		if not file.ends_with(".tres"):
			continue
		var def := load(ROUTES + file) as RouteDef
		_check(def != null, "%s loads" % file)
		if def == null:
			continue
		zones += 1
		var before := _failures
		for seed in SEEDS:
			var result: Dictionary = await harness.simulate(def, seed, def.duration)
			_check_result(def, seed, result)
		print("zone %s: %d seeds x %.1fs, %d failures" % [
			def.zone_id, SEEDS.size(), def.duration, _failures - before])
	_check(zones > 0, "simulated every zone file (at least one)")
	harness.free()
	_check(get_tree().get_nodes_in_group("player").is_empty()
		and get_tree().get_nodes_in_group("pocket").is_empty()
		and get_tree().get_nodes_in_group("hover_drone").is_empty()
		and get_tree().get_nodes_in_group("hazard").is_empty(), "simulation frees players and spawned nodes")
	print("runner spawn sim runtime: %.3fs" % ((Time.get_ticks_msec() - started) / 1000.0))
	print("runner spawn sim: %d failures" % _failures)
	get_tree().quit(1 if _failures else 0)


func _check_result(def: RouteDef, seed: int, result: Dictionary) -> void:
	var label := "%s seed %d" % [def.zone_id, seed]
	var counts := {}
	for kind in KINDS:
		counts[kind] = 0
	var ground: Array[int] = []
	var emitters: Array[int] = []
	var lasers: Array[int] = []
	var hazards: Array[int] = []
	var valid_lanes := true
	var alternating := true
	var emitter_gaps := true
	var last_lane := -1
	for entry: Dictionary in result.spawn_log:
		counts[entry.kind] = counts.get(entry.kind, 0) + 1
		if entry.kind in ["target", "emitter"]:
			valid_lanes = valid_lanes and entry.lane >= 0 and entry.lane < GameState.lane_count
			alternating = alternating and entry.lane != last_lane
			last_lane = entry.lane
			ground.append(entry.z)
			hazards.append(entry.z)
		if entry.kind == "emitter":
			if not emitters.is_empty():
				# spawn_log rounds z to metres; allow only its quantisation error.
				emitter_gaps = emitter_gaps and abs(entry.z - emitters.back()) >= floori(def.emitter_min_gap)
			emitters.append(entry.z)
		elif entry.kind == "laser":
			lasers.append(entry.z)
			hazards.append(entry.z)
		elif entry.kind in ["drone_cross", "drone_hover"]:
			hazards.append(entry.z)
	_check(valid_lanes, label + " ground lanes are in range")
	_check(alternating, label + " consecutive ground entries change lane")
	_check(emitter_gaps, label + " emitters respect minimum z gap (rounded log)")
	_check(result.peak_clusters <= 1, label + " at most one live battle cluster")
	_check(result.peak_hover <= def.max_hover, label + " hover count respects cap")
	_check(is_equal_approx(result.simulated_time, def.duration)
		and abs(result.distance - HARNESS.SPEED * result.simulated_time) < 1.0,
		label + " completed the full run at base speed")
	_check_rates(def, label, counts, result)

	var near_emitters := 0
	for laser_z in lasers:
		for emitter_z in emitters:
			if abs(laser_z - emitter_z) <= def.row_spacing:
				near_emitters += 1 # Count each laser once, even near two emitters.
				break
	# Include leading/trailing empty distance across the spawned ground corridor.
	ground.append(roundi(-def.spawn_ahead))
	ground.append(roundi(-def.spawn_ahead - result.distance))
	ground.sort()
	var longest_ground_gap := 0
	for i in range(1, ground.size()):
		longest_ground_gap = maxi(longest_ground_gap, ground[i] - ground[i - 1])
	hazards.sort()
	var shortest_hazard_gap := -1 # -1 means fewer than two hazards.
	for i in range(1, hazards.size()):
		var gap := hazards[i] - hazards[i - 1]
		if shortest_hazard_gap < 0 or gap < shortest_hazard_gap:
			shortest_hazard_gap = gap
	var rates := PackedStringArray()
	for kind in KINDS:
		rates.append("%s=%.2f" % [kind, counts[kind] * 60.0 / result.simulated_time])
	print("MEASURE %s: %.1fs; per_min {%s}; lasers_near_emitter=%d; longest_ground_gap=%dm; shortest_hazard_gap=%dm; peak_pockets=%d; peak_clusters=%d; peak_hover=%d; clusters=%d; battle_busy=%.1f%%" % [
		label, result.simulated_time, ", ".join(rates), near_emitters,
		longest_ground_gap, shortest_hazard_gap, result.peak_pockets,
		result.peak_clusters, result.peak_hover, result.cluster_count,
		100.0 * result.battle_busy_fraction])


func _band(count: int, expected: float, low: float, high: float, label: String) -> void:
	# Two events' slack handles startup and rare kinds without claiming that a
	# Bernoulli choice must appear in every finite sample. Bands are set before runs.
	var minimum := maxi(0, floori(expected * low) - 2)
	var maximum := ceili(expected * high) + 2
	_check(count >= minimum and count <= maximum,
		"%s count %d in [%d, %d] (expected %.1f)" % [label, count, minimum, maximum, expected])


func _check_rates(def: RouteDef, label: String, counts: Dictionary, result: Dictionary) -> void:
	var seconds: float = result.simulated_time
	var rows := HARNESS.SPEED * seconds / def.row_spacing
	var ground_expected := rows * def.spawn_chance
	# Emitters suppress further emitters for the intervening rows. This renewal
	# estimate accounts for that gap instead of assuming independent emitter rolls.
	var blocked_rows := maxi(0, ceili(def.emitter_min_gap / def.row_spacing) - 1)
	var probability := def.spawn_chance * def.emitter_chance
	var emitter_expected := rows * probability / (1.0 + probability * blocked_rows)
	_band(counts.target + counts.emitter, ground_expected, 0.5, 1.5, label + " ground")
	_band(counts.target, ground_expected - emitter_expected, 0.5, 1.5, label + " target")
	_band(counts.emitter, emitter_expected, 0.5, 1.5, label + " emitter")
	if def.laser_interval > 0.0:
		_band(counts.laser, seconds / def.laser_interval, 0.5, 1.5, label + " laser")
	else:
		_check(counts.laser == 0, label + " disabled lasers do not spawn")
	# A pocket lives until its initial z is passed by 40 m and the next 1s
	# cleanup. Battles can skip timer opportunities while any pocket remains.
	var residence := (def.cluster_z_max + def.cluster_z_spread + 40.0) / HARNESS.SPEED + 1.0
	var min_clusters := floori(seconds / (residence + def.battle_interval * 1.2))
	var max_clusters := ceili(seconds / (def.battle_interval * 0.8)) + 1
	_check(result.cluster_count >= min_clusters and result.cluster_count <= max_clusters,
		label + " battle calls follow interval and lifetime bounds")
	_check(counts.battle >= result.cluster_count * def.cluster_min
		and counts.battle <= result.cluster_count * def.cluster_max,
		label + " battle pockets follow cluster size bounds")
	# Air opportunities are skipped during battles, with doubled cooldowns.
	# Use measured free time and a deliberately wider band for that scheduling
	# effect. Individual mode bands also allow random selection and the hover cap;
	# the combined air assertion prevents two zero counts passing these bands.
	var air_expected: float = seconds * (1.0 - result.battle_busy_fraction) / def.air_interval
	_band(counts.drone_cross + counts.drone_hover, air_expected, 0.25, 1.75, label + " air")
	_band(counts.drone_hover, air_expected * def.hover_chance, 0.0, 2.0, label + " drone_hover")
	_band(counts.drone_cross, air_expected * (1.0 - def.hover_chance), 0.0, 2.0, label + " drone_cross")
