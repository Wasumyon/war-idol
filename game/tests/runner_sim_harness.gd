extends Node
## Reusable fixed-frame simulation; no run scene, camera, HUD or player collisions.
## Add this helper to the tree, then await simulate(). Run at --fixed-fps 60.

const SPEED := 26.0 # player_craft.gd's base_speed.

class SimRun extends Node:
	var route_def: RouteDef
	var rng: RandomNumberGenerator
	var elapsed := 0.0

	func _physics_process(delta: float) -> void:
		elapsed += delta

	func intensity() -> float:
		return route_def.intensity.sample(clampf(elapsed / route_def.duration, 0.0, 1.0)) if route_def.intensity != null else 1.0

class FakePlayer extends Node3D:
	var speed := SPEED

	func _physics_process(delta: float) -> void:
		position.z -= speed * delta

class ObservedSpawner extends LaneSpawner:
	# Observe actual calls, rather than treating each pocket as a cluster or
	# guessing clusters from their random positions. All spawn behaviour is super's.
	var cluster_count := 0
	var pocket_clusters := {}
	var timed_spawns: Array[Dictionary] = []
	var cluster_times: Array[float] = []

	func _log_spawn(kind: String, lane: int, z: float) -> void:
		super._log_spawn(kind, lane, z)
		timed_spawns.append({"kind": kind, "t": _run.elapsed})

	func _spawn_battle() -> void:
		cluster_count += 1
		cluster_times.append(_run.elapsed)
		super._spawn_battle()
		for child in get_children():
			if child is BattlePocket and not pocket_clusters.has(child.get_instance_id()):
				pocket_clusters[child.get_instance_id()] = cluster_count


## speed is the fake rig's speed; on_frame (optional) is called each physics frame with the
## FakePlayer, the spawner and the run, for tests that watch the world.
func simulate(def: RouteDef, seed: int, seconds: float, speed := SPEED, on_frame := Callable()) -> Dictionary:
	# Start between frames so every seed gets the same initial frame ordering.
	await get_tree().process_frame
	var run := SimRun.new()
	run.route_def = def
	run.rng = RandomNumberGenerator.new()
	run.rng.seed = seed
	add_child(run)
	var player := FakePlayer.new()
	player.speed = speed
	run.add_child(player)
	player.add_to_group("player")
	var spawner := ObservedSpawner.new()
	run.add_child(spawner)

	var frames := roundi(seconds * Engine.physics_ticks_per_second)
	var peak_pockets := 0
	var peak_hover := 0
	var peak_clusters := 0
	var busy_frames := 0
	for frame in frames:
		await get_tree().physics_frame
		if on_frame.is_valid():
			on_frame.call(player, spawner, run)
		# physics_frame precedes this tick's physics callbacks. It sees the previous
		# idle frame's completed spawn calls, including anything queued for deletion.
		var pockets := get_tree().get_nodes_in_group("pocket")
		var clusters := {}
		for pocket in pockets:
			clusters[spawner.pocket_clusters[pocket.get_instance_id()]] = true
		peak_pockets = maxi(peak_pockets, pockets.size())
		peak_clusters = maxi(peak_clusters, clusters.size())
		peak_hover = maxi(peak_hover, get_tree().get_nodes_in_group("hover_drone").size())
		if not pockets.is_empty():
			busy_frames += 1

	# Finish the final tick and its idle processing before taking the log. Sample
	# that final idle frame on the next physics boundary as well.
	await get_tree().physics_frame
	var final_clusters := {}
	var final_pockets := get_tree().get_nodes_in_group("pocket")
	for pocket in final_pockets:
		final_clusters[spawner.pocket_clusters[pocket.get_instance_id()]] = true
	peak_pockets = maxi(peak_pockets, final_pockets.size())
	peak_clusters = maxi(peak_clusters, final_clusters.size())
	peak_hover = maxi(peak_hover, get_tree().get_nodes_in_group("hover_drone").size())
	var result := {
		"spawn_log": spawner.spawn_log.duplicate(true),
		"timed_spawns": spawner.timed_spawns.duplicate(true),
		"cluster_times": spawner.cluster_times.duplicate(),
		"simulated_time": frames / float(Engine.physics_ticks_per_second),
		"distance": -player.position.z,
		"peak_pockets": peak_pockets,
		"peak_hover": peak_hover,
		"peak_clusters": peak_clusters,
		"cluster_count": spawner.cluster_count,
		"battle_busy_fraction": busy_frames / float(frames),
	}
	# Free the entire ownership tree, including projectiles fired by the enemies.
	run.free()
	return result
