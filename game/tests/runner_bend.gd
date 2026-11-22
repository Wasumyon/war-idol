extends Node
## Fixed-fps presentation, replay and sightline regression checks.

const SEGMENT := preload("res://minigames/runner/runner_segment.tscn")
const MAIN := preload("res://main/main.gd")
const TRANSITION := preload("res://main/transition.gd")
const PANEL := preload("res://ui/debug.gd")
# Captured before ticket 005 changes, on 8a54529, with runner_routes' 600-frame
# replay setup. Regenerated for ticket 011 (the battles and sweeps draw from the same seeded stream).
# Extended for ticket 015: the replay now keeps the run live (it used to stop at "run over" after
# three hits, which cut the log short); the first 11 entries are unchanged. Compare the actual
# entries, not just two new-code replays.
const BASELINE := [
	["drone_hover", -1, -200], ["battle", -1, -88], ["battle", -1, -92],
	["battle", -1, -87], ["battle", -1, -100], ["laser", -1, -109], ["target", 4, -150],
	["target", 1, -170], ["emitter", 2, -190], ["target", 3, -210], ["target", 2, -230],
	["target", 1, -270], ["emitter", 3, -290], ["target", 1, -310], ["target", 0, -350],
	["target", 2, -370], ["battle", -1, -339], ["battle", -1, -319], ["battle", -1, -366],
	["battle", -1, -354]
]
const STRETCHES := ["left", "right", "rise", "crest"]
var _failures := 0


func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		_failures += 1


func _ready() -> void:
	_start.call_deferred()


func _start() -> void:
	_check_formula()
	_check_entities_and_toggle()
	_check_filming()
	await get_tree().process_frame
	await get_tree().process_frame
	await _replay_off()
	await _visibility(false)
	await _visibility(true)
	print("runner bend: %d failures" % _failures)
	get_tree().quit(1 if _failures else 0)


func _segment() -> Node:
	var seg := SEGMENT.instantiate()
	seg.begin({"zone": "supply_road", "seed": 1234, "debug_run": true, "rev_up": false})
	add_child(seg)
	return seg


func _check_formula() -> void:
	var bend := RunnerBend.new()
	var def := RunnerBend.test_route(RouteDef.load_zone("supply_road"))
	bend.sample_route(def, 150.0, 7.0)
	_check(bend.offset(Vector3(3, 4, 7), 7) == Vector3.ZERO
		and bend.offset(Vector3(3, 4, 20), 7) == Vector3.ZERO, "zero offset at and behind camera")
	_check(bend.offset(Vector3(0, 0, -13), 7).is_equal_approx(
		bend.offset(Vector3(0, 0, -3), 7) * 4.0), "offset grows with distance squared")
	var source := FileAccess.get_file_as_string("res://minigames/runner/ground.gdshader")
	_check(source.contains("float d = max(0.0, cam_z - world_pos.z);")
		and source.contains("vec3 offset = vec3(bend_cx * d * d, bend_cy * d * d, 0.0) * bend_scale;")
		and source.contains("vec4(world_pos + offset, 1.0)"), "shader source uses the tested world-space formula")
	var agrees := true
	for distance in [0.0, 150.0, 450.0, 750.0, 1050.0, 1350.0]:
		bend.sample_route(def, distance, -100.0)
		for pos in [Vector3(4, 3, 20), Vector3(4, 3, -100), Vector3(-8, 0, -220), Vector3(50, 9, -500)]:
			# GDScript equivalent of the exact shader source checked above.
			var d := maxf(0.0, bend.cam_z - pos.z)
			var offset := Vector3(bend.cx * d * d, bend.cy * d * d, 0.0) * bend.scale
			agrees = agrees and (pos + offset).is_equal_approx(bend.visual(pos))
	_check(agrees, "shader displacement agrees with RunnerBend for all four stretches")
	bend.sample_route(def, 150, 0)
	var first := bend.cx
	bend.sample_route(def, 1350, 0)
	_check(first == bend.cx and first < 0, "curves loop by distance and preserve negative values")
	bend.sample_route(def, 750, 0)
	_check(bend.visual(Vector3(0, 0, -120)).y > 0, "positive y rises")
	bend.sample_route(def, 1050, 0)
	_check(bend.visual(Vector3(0, 0, -120)).y < 0, "negative y crests")
	def.bend_x = null
	def.bend_y = null
	bend.sample_route(def, 100, 0)
	_check(bend.visual(Vector3(1, 2, -120)) == Vector3(1, 2, -120), "null curves mean no bend")
	for zone in ["supply_road", "perimeter", "sulfur_pits"]:
		_check(RouteDef.load_zone(zone).bend_scale == 0.0, zone + " remains bend off")


func _check_entities_and_toggle() -> void:
	var seg := _segment()
	var run: Node = seg._run
	var spawner: Node3D = run.get_node("Spawner")
	var drone := Drone.new()
	drone.rng = run.rng
	var pocket := BattlePocket.new()
	pocket.rng = run.rng
	var emitter := HazardEmitter.new()
	emitter.rng = run.rng
	var entities: Array[Node3D] = [FilmTarget.new(), drone, pocket, emitter,
		Hazard.new(), Laser.new(), Blast.new(), Explosion.new(), Tracer.new()]
	for i in entities.size():
		spawner.add_child(entities[i])
		entities[i].position = Vector3(10.0 * i, 2, -120)
	# The imported drone has finished _model_center before any visual is offset.
	var before := {}
	var meshes := spawner.find_children("*", "GeometryInstance3D", true, false)
	var collisions := spawner.find_children("*", "CollisionShape3D", true, false)
	for mesh in meshes:
		if mesh is Hazard.ShadowDot:
			mesh._place()   # it places itself each frame; settle it under the moved shot
	for node in meshes + collisions + entities:
		before[node] = node.global_transform
	var camera_before: Transform3D = run.cam.global_transform
	var player_before: Transform3D = run.player.global_transform
	var stage: RouteDef = run.route_def
	# Exercise the actual F8 callback without starting Main's calendar or saves.
	var main := MAIN.new()
	main.transition = TRANSITION.new()
	main.current = seg
	var panel := PANEL.new()
	main.add_child(panel)
	panel._ready()
	_check(panel._hotkeys.has(KEY_F8), "debug panel registers F8")
	panel._hotkeys[KEY_F8].call()
	_check(run.route_def != stage and stage.bend_scale == 0.0
		and run.route_def.bend_scale == 0.0004, "F8 duplicates the stage without modifying it")
	# Put the camera on the rise by moving only the test's distance origin.
	run._start_z = 750.0
	for frame in 300:
		run.update_bend_visuals()
	var visuals_ok := true
	var straight_ok := true
	for mesh in meshes:
		var entity: Node3D = mesh.get_parent_node_3d()
		while entity.get_script() == null and not entity is Area3D:
			entity = entity.get_parent_node_3d()
		var rest: Transform3D = before[mesh]
		var expected: Vector3 = rest.origin + run.bend.offset(entity.global_position, run.cam.global_position.z)
		if mesh is Hazard.ShadowDot:
			# The dodge shot's shadow sits on the bent road under its shot.
			mesh._place()
			var ground := Vector3(entity.global_position.x, 0.03, entity.global_position.z)
			expected = ground + run.bend.offset(ground, run.cam.global_position.z)
		if not mesh.global_position.is_equal_approx(expected):
			print("MESH mismatch ", mesh.get_path(), " actual=", mesh.global_position, " expected=", expected)
		visuals_ok = visuals_ok and mesh.global_position.is_equal_approx(expected)
	for node in collisions + entities:
		straight_ok = straight_ok and node.global_transform == before[node]
	_check(meshes.size() == 16 and visuals_ok, "all 16 entity meshes, including imported drone, nested fighters and the dodge shot's shadow, bend without drift")
	_check(straight_ok and run.player.global_transform == player_before
		and run.cam.global_transform == camera_before, "roots, collisions, player and camera never move with the bend")
	# Parent scaling and rotation must not scale/rotate the world-space offset.
	entities[0].scale = Vector3(2, 3, 4)
	entities[0].rotation.y = 0.7
	run.update_bend_visuals()
	var mesh: MeshInstance3D = entities[0].get_child(0)
	_check(mesh.global_position.is_equal_approx(run.bend.visual(entities[0].global_position)),
		"rigid offsets survive rotated and scaled entity roots")
	entities[0].transform = before[entities[0]]
	var ground: ShaderMaterial = run.get_node("Ground").material_override
	var lane: ShaderMaterial = run.get_node("LaneLines").material
	_check(ground.get_shader_parameter("bend_cy") == run.bend.cy
		and lane.get_shader_parameter("bend_scale") == run.bend.scale,
		"ground and lane strips receive the same bend uniforms")
	_check(run.get_node("Backdrop").position.y > 0 and run._debug_label.text.contains("bend on"),
		"backdrop and HUD reflect the test bend")
	panel._hotkeys[KEY_F8].call()
	var restored := true
	for node in meshes + collisions + entities:
		if node is Hazard.ShadowDot:
			node._place()
		restored = restored and node.global_transform.is_equal_approx(before[node])
	_check(run.route_def == stage and restored and run.get_node("Backdrop").position.x == 0.0
		and run.get_node("Backdrop").position.y == 0.0
		and run._debug_label.text.contains("bend off"), "second F8 restores the stage and all straight visual positions")
	main.transition.free()
	main.free()
	seg.free()


func _check_filming() -> void:
	var seg := _segment()
	var run: Node = seg._run
	var subject := FilmTarget.new()
	run.get_node("Spawner").add_child(subject)
	subject.position = Vector3(0, 1.4, -120)
	run._start_z = 750.0
	var straight: Vector2 = run.cam.unproject_position(subject.global_position)
	var proximity: float = run._proximity_mult(subject)
	run.debug_toggle_bend()
	var drawn: Vector2 = run.cam.unproject_position(run.bend.visual(subject.global_position))
	run._reticle_pos = drawn
	_check(run._film_target() == subject, "120m target films at its bent screen position")
	_check(run._proximity_mult(subject) == proximity, "filming proximity keeps the straight distance")
	print("FILMING 120m: straight=", straight, " drawn=", drawn, " reticle half=", run._reticle_half())
	# Edge check: the drawn point sits 3 px inside the viewfinder's edge on the axis the
	# bend moved it most; the straight point is then outside, so only the drawn one films.
	var shift := drawn - straight
	var half: Vector2 = run._reticle_half()
	var edge := Vector2.ZERO
	if absf(shift.x) / half.x >= absf(shift.y) / half.y:
		edge.x = signf(shift.x) * (half.x - 3.0)
	else:
		edge.y = signf(shift.y) * (half.y - 3.0)
	run._reticle_pos = drawn + edge
	var straight_out: bool = absf(straight.x - run._reticle_pos.x) > half.x or absf(straight.y - run._reticle_pos.y) > half.y
	_check(straight_out and run._film_target() == subject,
		"bend on: viewfinder edge holds the drawn point and not the straight one, and films")
	run._reticle_pos = straight - edge
	var drawn_out: bool = absf(drawn.x - run._reticle_pos.x) > half.x or absf(drawn.y - run._reticle_pos.y) > half.y
	_check(drawn_out and run._film_target() == null,
		"bend on: a viewfinder holding only the straight point films nothing")
	run.debug_toggle_bend()
	run._reticle_pos = straight
	_check(run._film_target() == subject, "bend off films at the original straight screen position")
	seg.free()


func _replay_off() -> void:
	await get_tree().process_frame
	var seg := _segment()
	var run: Node = seg._run
	# Unattended, the rig takes hits; since ticket 015 the last shield starts a finale and the
	# world stops when it ends, so keep the run live for the whole replay.
	run.shields = 100000
	var straight := true
	var observed := 0
	for frame in 600:
		await get_tree().process_frame
		for entry: Dictionary in run.get_node("BendVisuals")._entries.values():
			var node = entry.node.get_ref()
			if node != null:
				observed += 1
				straight = straight and node.position == entry.rest
	var log: Array = run.get_node("Spawner").spawn_log
	var rows := []
	for entry: Dictionary in log:
		rows.append([entry.kind, entry.lane, entry.z])
	_check(rows == BASELINE, "bend-off 600-frame replay matches the pre-ticket spawn log exactly")
	_check(straight and observed > 1000, "every registered visual stays at its rest position throughout 600 live frames")
	seg.free()


func _visibility(on: bool) -> void:
	await get_tree().process_frame
	var seg := _segment()
	var run: Node = seg._run
	run.shields = 100000 # Keep sampling even if the unattended player takes hits.
	Input.action_press("accelerate")
	run.player.speed = 44.0
	if on:
		run.debug_toggle_bend()
	var observations := {}
	var shortest := [INF, INF, INF, INF]
	var counts := [0, 0, 0, 0]
	var destroyed := 0
	var frames := 0
	var update_usec := 0
	var started := Time.get_ticks_usec()
	for frame in 5400:
		await get_tree().physics_frame
		# At this boundary the preceding idle frame (including BendVisuals) is
		# complete. All roots, camera and curve samples belong to the same frame.
		frames += 1
		for node in run.get_node("Spawner").get_children():
			if not (node is FilmTarget or node is HazardEmitter):
				continue
			var id := node.get_instance_id()
			if not observations.has(id):
				var phase := fposmod(-run.player.position.z, 1200.0) / 1200.0
				observations[id] = {"node": weakref(node), "stretch": mini(3, int(phase * 4)),
					"window": 0.0, "longest": 0.0, "passed": false}
		for id in observations.keys():
			var obs: Dictionary = observations[id]
			var node = obs.node.get_ref()
			if node == null:
				if not obs.passed:
					destroyed += 1
				observations.erase(id)
				continue
			if obs.passed:
				continue
			if node.global_position.z >= run.player.global_position.z:
				shortest[obs.stretch] = minf(shortest[obs.stretch], obs.longest)
				counts[obs.stretch] += 1
				obs.passed = true
				continue
			var pos: Vector3 = run.bend.visual(node.global_position)
			var visible: bool = not run.cam.is_position_behind(pos) and get_viewport().get_visible_rect().has_point(run.cam.unproject_position(pos))
			obs.window = obs.window + 1.0 / 60.0 if visible else 0.0
			obs.longest = maxf(obs.longest, obs.window)
		# CPU presentation cost only, excluding spawning and physics. The ordinary
		# idle update still runs; this extra idempotent call consumes no RNG.
		var tick := Time.get_ticks_usec()
		run.update_bend_visuals()
		update_usec += Time.get_ticks_usec() - tick
	Input.action_release("accelerate")
	for i in 4:
		print("VISIBILITY bend %s %s: shortest continuous on-screen window %.3fs; %d ground hazards passed at 44m/s" % [
			"on" if on else "off", STRETCHES[i], shortest[i], counts[i]])
		_check(counts[i] > 0, "visibility sampled " + STRETCHES[i])
		if not on:
			_check(shortest[i] >= 1.0, "bend off " + STRETCHES[i] + " gives at least 1s on screen")
	print("VISIBILITY destroyed before arrival=%d; observations still ahead are excluded" % destroyed)
	print("PERFORMANCE bend %s: headless CPU wall %.3fms/frame; presentation update %.3fms/frame (%d frames; no GPU measurement)" % [
		"on" if on else "off", (Time.get_ticks_usec() - started) / 1000.0 / frames,
		update_usec / 1000.0 / frames, frames])
	seg.free()
