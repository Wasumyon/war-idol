extends Node3D
## Real player script and collision shapes, with real Drone._fire ORANGE Hazards.
## Only the Player subtree of run.tscn is retained: no spawner, HUD or run damage rules.

const RUN := preload("res://minigames/runner/run.tscn")
const SEGMENT := preload("res://minigames/runner/runner_segment.tscn")
const XS := [-14.0, -7.0, 0.0, 7.0, 14.0]
const YS := [7.0, 9.0, 11.0]
const DISTANCES := [30.0, 60.0, 90.0, 120.0, 150.0]

var _failures := 0
var _hits := 0
var _player: Node3D
var _drone: Drone


func on_player_hit() -> void:
	_hits += 1


func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		_failures += 1


func _ready() -> void:
	_start.call_deferred()


func _start() -> void:
	var started := Time.get_ticks_msec()
	# The segment establishes the normal action map; the real player runs headless.
	var segment := SEGMENT.instantiate()
	segment.free()
	var run := RUN.instantiate()
	_player = run.get_node("Player")
	run.remove_child(_player)
	run.free()
	add_child(_player)
	_drone = Drone.new()
	_drone.shot = Drone.Shot.ORANGE
	_drone.rng = RandomNumberGenerator.new()
	_drone.rng.seed = 1234
	add_child(_drone)
	_drone.set_physics_process(false)
	var ground_hits := 0
	var trials := 0
	for speed in [26.0, 44.0]:
		for lane in GameState.lane_count:
			var lane_hits := 0
			for x in XS:
				for y in YS:
					for distance in DISTANCES:
						var hits := await _shot(lane, speed, Vector3(x, y, -distance), -1.0)
						trials += 1
						lane_hits += hits
						if hits > 0:
							print("GROUNDED HIT lane=%d speed=%.0f origin=%s hits=%d" % [lane, speed, str(Vector3(x, y, -distance)), hits])
			ground_hits += lane_hits
			_check(lane_hits == 0, "grounded lane %d at %.0fm/s: 75 ORANGE shots, %d hits" % [lane, speed, lane_hits])
	print("RULES grounded: %d shots; x=-14..14, y=7..11, ahead=30..150m; hits=%d; real input-driven player, original Hitbox and StreamHit" % [trials, ground_hits])
	# Slow control is available in play. Sweep jump onset with its real 14m/s speed,
	# jump velocity and gravity; do not enlarge the hitboxes or lift the player.
	_check(await _shot(2, 14.0, Vector3(0, 7, -30), -1.0) == 0,
		"the jump positive-control shot also clears a grounded rig at slow speed")
	var jump_hits := 0
	for delay_frames in range(0, 31):
		var delay := delay_frames / 60.0
		var hits := await _shot(2, 14.0, Vector3(0, 7, -30), delay)
		if hits > 0:
			jump_hits += hits
			print("RULES jump hit: lane=2 speed=14 (slow control) origin=(0,7,-30); jump starts %.4fs after firing; jump_speed=8.5 gravity=22; hits=%d" % [delay, hits])
			break
	_check(jump_hits > 0, "a real jump into an ORANGE shot triggers the actual player hit callback")
	print("runner rules runtime: %.3fs" % ((Time.get_ticks_msec() - started) / 1000.0))
	print("runner rules: %d failures" % _failures)
	get_tree().quit(1 if _failures else 0)


func _shot(lane: int, speed: float, origin: Vector3, jump_delay: float) -> int:
	for node in get_tree().get_nodes_in_group("hazard"):
		node.free()
	Input.action_release("jump")
	Input.action_release("accelerate")
	Input.action_release("brake")
	if speed == 44.0:
		Input.action_press("accelerate")
	elif speed == 14.0:
		Input.action_press("brake")
	_player.lane = lane
	_player.position = Vector3(GameState.lane_x(lane), 0, 0)
	_player.speed = speed
	_player._height = 0.0
	_player._vy = 0.0
	_player._grounded = true
	_player._jump_cd = 0.0
	_drone.position = origin
	_drone._fire()
	_check_shot_exists()
	_hits = 0
	var frame := 0
	while not get_tree().get_nodes_in_group("hazard").is_empty() and frame < 240:
		if jump_delay >= 0.0 and frame == roundi(jump_delay * 60.0):
			Input.action_press("jump")
		await get_tree().physics_frame
		# Finish physics callbacks and collision signals before reading results.
		await get_tree().process_frame
		Input.action_release("jump")
		frame += 1
	return _hits


func _check_shot_exists() -> void:
	var shots := get_tree().get_nodes_in_group("hazard")
	if shots.size() != 1 or not shots[0] is Hazard or shots[0].filmer:
		_check(false, "Drone._fire must create exactly one real ORANGE Hazard")
