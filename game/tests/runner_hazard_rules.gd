extends Node3D
## Ticket 009's hazard rules:
##   - over a seeded run, the three caps hold (5 car-lethal, 60 overhead, 1 duck
##     threat), counting drones' reserved warning slots, and every drone warning
##     is followed by a shot;
##   - a car centred in the lane next to an emitter is never hit by the tower
##     (and one in the emitter's own lane is, as a control);
##   - the blast's hit radius stays at or under 1.8 m.
## Run at --fixed-fps 60 (tools/run_tests.ps1 does this for runner_* tests).

const SEGMENT := preload("res://minigames/runner/runner_segment.tscn")
const RUN := preload("res://minigames/runner/run.tscn")
const SEED := 20261120
const ZONE := "sulfur_pits"   # the hardest stage: the most fire
const SECONDS := 60.0

var _failures := 0
var _hits := 0


func on_player_hit() -> void:
	_hits += 1


func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		_failures += 1


func _ready() -> void:
	_start.call_deferred()


func _start() -> void:
	await _check_caps()
	await _check_emitter()
	await _check_blast()
	print("runner hazard rules: %d failures" % _failures)
	get_tree().quit(1 if _failures else 0)


func _check_caps() -> void:
	var seg := SEGMENT.instantiate()
	seg.begin({"zone": ZONE, "seed": SEED})
	add_child(seg)
	await get_tree().physics_frame
	var run: Node = seg._run
	run.shields = 1000000   # keep the run going however often it is hit
	var groups := [Hazard.GROUP_LETHAL, Hazard.GROUP_OVERHEAD, Hazard.GROUP_DUCK]
	var peaks := {}
	for g in groups:
		peaks[g] = 0
	var over := {}
	var unreserved := 0
	var warnings := 0
	var first_shots := 0
	var broken_promises := 0
	var held_frames := 0
	# Drone id -> what it was doing last frame.
	var seen := {}
	for frame in roundi(SECONDS * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
		for g in groups:
			var n := Hazard.live_count(get_tree(), g)
			peaks[g] = maxi(peaks[g], n)
			if n > int(Hazard.CAPS[g]):
				over[g] = true
		var now := {}
		for node in get_tree().get_nodes_in_group("damaging"):
			if not node is Drone or node.is_queued_for_deletion():
				continue
			var d: Drone = node
			var state := {"warning": d._telling or d._charging, "beam": d._charging,
				"burst": d._burst_left}
			if state.warning and not d.is_in_group(d.cap_group()):
				unreserved += 1
			# Due to fire but not warning: held off because the cap (or the deadzone) says no.
			if d._cool <= 0.0 and not state.warning and state.burst == 0:
				held_frames += 1
			var id := d.get_instance_id()
			if seen.has(id):
				var was: Dictionary = seen[id]
				if was.warning and not state.warning:
					warnings += 1
					if was.beam:
						first_shots += 1   # _fire_beam spawns its laser unconditionally
				# The burst's first shot is due on the tick after the warning ends.
				if not was.warning and was.burst == d.burst_count:
					if state.burst == d.burst_count - 1:
						first_shots += 1
					else:
						broken_promises += 1
			now[id] = state
		seen = now
	for g in groups:
		_check(not over.has(g), "%s never exceeds its cap of %d over %.0fs of %s seed %d (peak %d)" % [
			g, Hazard.CAPS[g], SECONDS, ZONE, SEED, peaks[g]])
	_check(unreserved == 0, "a drone holds its cap slot for the whole warning (%d frames without)" % unreserved)
	_check(warnings >= 5, "the seeded run has drone warnings to test (%d)" % warnings)
	_check(held_frames > 0, "a full cap held a drone's warning off for a while (%d frames)" % held_frames)
	_check(broken_promises == 0 and first_shots >= warnings - 2,
		"every drone warning is followed by a shot (%d warnings, %d first shots, %d missed)" % [
			warnings, first_shots, broken_promises])
	print("CAPS peaks: lethal %d, overhead %d, duck %d" % [
		peaks[Hazard.GROUP_LETHAL], peaks[Hazard.GROUP_OVERHEAD], peaks[Hazard.GROUP_DUCK]])
	seg.queue_free()
	await get_tree().process_frame


## The real player (Hitbox and all) stands still while a real emitter's tower
## slides through it, in the next lane and, as a control, in the same lane.
func _check_emitter() -> void:
	var run := RUN.instantiate()
	var player: Node3D = run.get_node("Player")
	run.remove_child(player)
	run.free()
	add_child(player)
	player.set_physics_process(false)
	for case in [[2, 1], [2, 3], [0, 1], [4, 3], [2, 2]]:
		var emitter_lane: int = case[0]
		var car_lane: int = case[1]
		player.position = Vector3(GameState.lane_x(car_lane), 0, 0)
		var e := HazardEmitter.new()
		add_child(e)
		e.set_process(false)   # the tower only: no pellets
		_hits = 0
		var z := -20.0
		while z <= 20.0:
			e.global_position = Vector3(GameState.lane_x(emitter_lane), 3.5, z)
			await get_tree().physics_frame
			await get_tree().process_frame
			z += 0.25
		e.free()
		if emitter_lane == car_lane:
			_check(_hits > 0, "control: an emitter in the car's own lane %d hits it" % car_lane)
		else:
			_check(_hits == 0, "an emitter in lane %d never hits a car centred in lane %d (%d hits)" % [
				emitter_lane, car_lane, _hits])
	var probe := HazardEmitter.new()
	_check(probe.hit_width() < GameState.lane_width and probe.hit_width() <= 3.2,
		"the emitter's hitbox (%.1f m) is narrower than a lane and than its art" % probe.hit_width())
	probe.free()
	player.free()


func _check_blast() -> void:
	var b := Blast.new()
	add_child(b)
	var ref: WeakRef = weakref(b)
	var peak := 0.0
	var frames := 0
	while ref.get_ref() != null and frames < 120:
		var blast: Blast = ref.get_ref()
		if not blast.is_queued_for_deletion():
			peak = maxf(peak, blast.hit_radius())
			if frames == 10:
				_check(blast.scale == Vector3.ONE, "the blast's root is not scaled (its hit sphere is sized directly)")
		await get_tree().physics_frame
		frames += 1
	_check(peak <= 1.8 + 0.001 and peak >= 1.5, "the blast's hit radius peaks at %.2f m (cap 1.8 m)" % peak)
