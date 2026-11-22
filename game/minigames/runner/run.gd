extends Node3D
## ============================================================================
## VERTICAL SLICE
## ============================================================================
##
## CONTROLS
##   A / D            strafe            W       boost
##   S / DOWN         brake (the vehicle only)
##   SPACE            jump (cooldown)
##   LEFT MOUSE held, duck / cover (avoids filmer attacks; suspends filming)
##   or front thumb
##   BACK THUMB, or Q snap (on the press; cooldown)
##   SHIFT            dash
##   RIGHT MOUSE      zoom (slower, tighter viewfinder)
##   mouse            aim the viewfinder
##   R                restart, debug builds only (runner_segment.gd)
##   ENTER or click   continue, on the results card (runner_segment.gd)
##
## HOW A RUN ENDS (ticket 015; no restarts, no "run over")
##   shields at zero  the MC calls it: "bailed", the burning finale (slowed, rig on fire, x2)
##   timer runs out   "complete": the same slowed finale, calm, no fire, no bonus
##   B held 1 s       "early": the player turns back; a short finale, full speed, no bonus
##   then the results card. start_finale() begins a finale; _end_run() stops the run.
##
## SCORING
##   Keep the viewfinder on a point of interest: FOLLOWERS accrue. DONATIONS
##   then trickle in at a rate that scales with your follower count.
##   Reticle colour = subject tier; the tag above = proximity multiplier.

const IFRAMES := 0.8

const NEAR_DIST := 12.0
const FAR_DIST := 140.0
const MAX_MULT := 4.0

const SNAP_COOLDOWN := 5.0
const SNAP_BURST := 320.0
const AIM_SLOW_MIN_TIER := 3 # a tier 3 or 4 subject under the viewfinder slows the world a little
# The shutter: a hit-stop, not slow motion. The world freezes this many frames with a white flash
# and a click, then goes straight back to full speed.
const SHUTTER_FRAMES := 3
const SHUTTER_STOP_SCALE := 0.001 # Engine.time_scale during the freeze (0 would stall the clock)
const SHUTTER_FLASH := 0.65      # the flash's opening alpha
const SHUTTER_FLASH_TIME := 0.16 # real seconds for it to fade
const SHUTTER_SFX := "res://assets/sfx/shutter_click.ogg" # sound slot: no file yet, so it stays silent
const SNAP_MIN_TIER := 2   # orange and above count as a "good snap"

const RETICLE_W := 100.0
const RETICLE_W_ZOOM := 84.0
const BASE_FOV := 78.0
const ZOOM_FOV := 46.0
const RETICLE_RATE_ZOOM := 7.0

const VIG_BASE := 0.22
const VIG_LOCK := 0.60
const VIG_RATE := 3.5

# Edge bump (player_craft.gd emits edge_bumped): a short camera shake, the lock flash, a sound.
const SHAKE_TIME := 0.25
const SHAKE_AMOUNT := 0.35
const BUMP_SFX := "res://assets/sfx/bump_thunk.ogg" # sound slot: no file yet, so it stays silent

# The burning finale's screen edge: a warm tint that fades in.
const WARM_COLOR := Color(1.0, 0.42, 0.1, 0.32)
const WARM_FADE_IN := 0.6
# After the finale the rig coasts to a stop while the card shows.
const COAST_DECEL := 9.0
# Early bail-out: hold this key for RouteDef.early_hold real seconds (not during the rev-up or
# a finale). B for "bail"; free of the driving and filming keys.
const BAIL_KEY := KEY_B

signal finale_started(kind: String)
signal run_ended

var route_def: RouteDef
var rng: RandomNumberGenerator
var start_t := 0.0
var skip_rev_up := false # debug and tests only (the segment arg "rev_up": false)
var restart := false # set by the segment on R: the shorter rev-up
var rev_up_active := false
var rev_up_t := 0.0
var rev_up_length := 0.0
var _chat: RevUpChat
var _lock: RouteLock
var alerts: VisorAlerts
var grazes: GrazeTracker
var graze_tag: GrazeTag
var director := TimeDirector.new()
var fatigue := FilmFatigue.new()
var graze_followers := 0.0 # followers from grazes alone, for the playtest read-out
var _shake := 0.0
var _bump_player: AudioStreamPlayer
var debug_run := false
var elapsed := 0.0
var _debug_label: Label
var bend := RunnerBend.new()
var _stage_def: RouteDef
var _start_z := 0.0
var _test_bend := false

var followers := 0.0
var money := 0.0
var shields := 0
var footage_by_type := {}
var run_active := true
var _iframe := 0.0
var _vig := VIG_BASE
var _reticle_pos := Vector2.ZERO
var _zoom := false
var _snap_cd := 0.0
var _snap_prev := false
var _aim_tier := 0       # the tier of what the viewfinder holds (set by the physics step)
var _film_mult := 1.0
var _seen_it := false
var _last_real_us := 0
var shutter_frames_left := 0
var _flash: ColorRect
var _shutter_player: AudioStreamPlayer

var outcome := ""            # "bailed", "complete" or "early" once a finale starts
var finale_active := false
var finale_burning := false  # the bailed finale: fire, warm edge, finale_mult
var finale_left := 0.0       # world seconds left in the finale
var finale_length := 0.0
var bail_progress := -1.0    # how far along the route the shields went (0-1), -1 if they did not
var _fire: RigFire
var _warm: TextureRect
var _coast := 0.0
var line_set := ""           # the BailOutLines set the finale plays
var subtitles: FinaleSubtitles
var card: ResultsCard
var graze_count := 0
var snap_count := 0
var best_snap := {}          # {} or {type, followers}: the snap that paid most
var bail_ring: BailRing
var bail_hold := 0.0         # real seconds the bail-out key has been held

@onready var player = $Player
@onready var cam: Camera3D = $Player/Camera3D
@onready var run_timer: Timer = $RunTimer
@onready var reticle = $HUD/Reticle
@onready var vignette: ColorRect = $HUD/Vignette
@onready var points_label: Label = $HUD/Points
@onready var money_label: Label = $HUD/Money
@onready var shields_label: Label = $HUD/Shields
@onready var speed_label: Label = $HUD/Speed
@onready var time_label: Label = $HUD/Time
@onready var cooldowns = $HUD/Cooldowns
@onready var snap_toast: Label = $HUD/SnapToast


func _ready() -> void:
	if route_def == null:
		route_def = RouteDef.load_zone("supply_road")
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	shields = route_def.start_shields
	_stage_def = route_def
	_start_z = player.global_position.z
	player.edge_bumped.connect(_on_edge_bumped)
	_apply_look()
	_lock = RouteLock.new()
	add_child(_lock)
	_lock.setup(player, $LaneLines.material, route_def.lock_color)
	alerts = VisorAlerts.new()
	reticle.visor_color = route_def.lock_color
	alerts.cue_color = route_def.lock_color
	$HUD.add_child(alerts)
	$Spawner.sweep_warned.connect(alerts.warn_sweep)
	grazes = GrazeTracker.new()
	grazes.player = player
	grazes.grazed.connect(_on_grazed)
	add_child(grazes)
	graze_tag = GrazeTag.new()
	graze_tag.color = route_def.lock_color
	$HUD.add_child(graze_tag)
	_flash = ColorRect.new()
	_flash.color = Color(1, 1, 1, 0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	$HUD.add_child(_flash)
	subtitles = FinaleSubtitles.new()
	subtitles.color = route_def.lock_color
	$HUD.add_child(subtitles)
	bail_ring = BailRing.new()
	bail_ring.color = route_def.lock_color
	bail_ring.key_name = OS.get_keycode_string(BAIL_KEY)
	$HUD.add_child(bail_ring)
	card = ResultsCard.new()
	card.color = route_def.lock_color
	$HUD.add_child(card)
	update_bend_visuals()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	run_timer.wait_time = route_def.duration
	run_timer.timeout.connect(_on_route_time_up)
	elapsed = clampf(start_t, 0.0, 1.0) * route_def.duration
	# The rev-up comes before the run. A debug start_t above 0 skips it.
	rev_up_length = route_def.rev_up_restart if restart else route_def.rev_up_first
	rev_up_active = elapsed <= 0.0 and rev_up_length > 0.0 and not skip_rev_up
	if rev_up_active:
		_begin_rev_up()
	elif elapsed < route_def.duration:
		run_timer.start(route_def.duration - elapsed)
	if OS.is_debug_build() and debug_run:
		_debug_label = Label.new()
		_debug_label.position = Vector2(16, 82)
		_debug_label.add_theme_font_size_override("font_size", 12)
		$HUD.add_child(_debug_label)
	_update_hud(1.0)
	if elapsed >= route_def.duration:
		outcome = "complete"
		_end_run()


func _apply_look() -> void:
	# Scene materials are shared resources; each run owns its changes.
	var sky: MeshInstance3D = $Backdrop/Sky
	sky.material_override = sky.material_override.duplicate()
	(sky.material_override as StandardMaterial3D).albedo_texture = route_def.sky_texture
	var far: MeshInstance3D = $Backdrop/Far
	far.material_override = far.material_override.duplicate()
	(far.material_override as StandardMaterial3D).albedo_texture = route_def.far_texture
	var ground: MeshInstance3D = $Ground
	ground.material_override = ground.material_override.duplicate()
	var material := ground.material_override as ShaderMaterial
	material.set_shader_parameter("flat_dark", route_def.flat_dark)
	material.set_shader_parameter("flat_light", route_def.flat_light)
	material.set_shader_parameter("track_color", route_def.track_color)


func intensity() -> float:
	return route_def.intensity.sample(clampf(elapsed / route_def.duration, 0.0, 1.0)) if route_def.intensity != null else 1.0


func _sample_bend() -> void:
	bend.sample_route(route_def, _start_z - player.global_position.z, cam.global_position.z)


func update_bend_visuals() -> void:
	_sample_bend()
	# 100 m behind, 1100 m ahead, well beyond the 480 m fog end. Snap to the
	# 2 m vertex grid so moving the plane never changes its bend tessellation.
	var center_z := floorf(player.global_position.z / 2.0) * 2.0 - 500.0
	$Ground.global_position.z = center_z
	$LaneLines.global_position.z = center_z
	bend.apply_material($Ground.material_override)
	bend.apply_material($LaneLines.material)
	$BendVisuals.apply($Spawner, bend)
	$Backdrop.apply_bend(bend)
	if _lock != null:
		_lock.apply_bend(bend)


func debug_toggle_bend() -> void:
	if not OS.is_debug_build():
		return
	_test_bend = not _test_bend
	route_def = RunnerBend.test_route(_stage_def) if _test_bend else _stage_def
	update_bend_visuals()
	_update_hud(1.0)


## Before the run: the rig cruises and speeds up from a fraction of base speed. The timer is held
## (it starts when this ends), the spawner is held (it reads rev_up_active), and the player can
## only steer.
func _begin_rev_up() -> void:
	rev_up_t = 0.0
	player.rev_up = true
	player.rev_scale = route_def.rev_up_start_speed
	player.speed = player.base_speed * player.rev_scale
	_chat = RevUpChat.new()
	$HUD.add_child(_chat)
	_chat.start(route_def.rev_up_lines, rev_up_length)
	_lock.begin_rev_up()


func _step_rev_up(delta: float) -> void:
	rev_up_t = minf(rev_up_length, rev_up_t + delta)
	var p := rev_up_t / rev_up_length
	_lock.set_progress(p)
	player.rev_scale = lerpf(route_def.rev_up_start_speed, 1.0, p * p * (3.0 - 2.0 * p))
	if rev_up_t >= rev_up_length:
		_finish_rev_up()


func _finish_rev_up() -> void:
	rev_up_active = false
	_chat.finish()
	_lock.finish()
	player.rev_up = false
	player.rev_scale = 1.0
	run_timer.start(route_def.duration - elapsed)


## A graze pays a burst of followers (scaled by how close it was and the chain, never by the
## game speed) and shows the tag. Grazes are exempt from fatigue.
func _on_grazed(info: Dictionary) -> void:
	var gain: float = float(info.followers) * route_def.follower_mult
	followers += gain
	graze_followers += gain
	graze_count += 1
	graze_tag.show_graze(int(info.chain), int(info.side))
	director.trigger_close_call()


func _on_edge_bumped(side: int) -> void:
	_shake = SHAKE_TIME
	_lock.flash(side)
	if _bump_player == null and ResourceLoader.exists(BUMP_SFX):
		_bump_player = AudioStreamPlayer.new()
		_bump_player.stream = load(BUMP_SFX)
		_bump_player.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
		add_child(_bump_player)
	if _bump_player != null:
		_bump_player.play()


func _update_shake(delta: float) -> void:
	_shake = maxf(0.0, _shake - delta)
	var k := _shake / SHAKE_TIME
	cam.h_offset = rng_shake() * SHAKE_AMOUNT * k
	cam.v_offset = rng_shake() * SHAKE_AMOUNT * k


## Shake uses its own noise, so it never disturbs the run's seeded random stream.
func rng_shake() -> float:
	return randf_range(-1.0, 1.0)


## Real time, not world time: the viewfinder, the cursor and the slow motion itself run here, so
## aiming never feels sluggish however far the world is slowed.
func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var real := clampf(float(now - _last_real_us) / 1.0e6, 0.0, 0.1) if _last_real_us > 0 else 0.0
	_last_real_us = now
	if not run_active:
		return
	# --- zoom (right mouse) ---
	_zoom = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	var target_fov: float = ZOOM_FOV if _zoom else BASE_FOV
	target_fov *= 1.0 - TimeDirector.AIM_PUSH_IN * director.push_in()
	cam.fov = lerp(cam.fov, target_fov, clamp(6.0 * real, 0.0, 1.0))

	# --- reticle follows the cursor; lags (slower) when zoomed ---
	var mouse := get_viewport().get_mouse_position()
	if _zoom:
		_reticle_pos = _reticle_pos.lerp(mouse, clamp(RETICLE_RATE_ZOOM * real, 0.0, 1.0))
	else:
		_reticle_pos = mouse
	var width: float = RETICLE_W_ZOOM if _zoom else RETICLE_W
	reticle.set_state(_reticle_pos, _aim_tier, _film_mult, width, _seen_it)

	# --- slow motion: the world's speed and the sound's pitch ---
	_flash.color.a = maxf(0.0, _flash.color.a - SHUTTER_FLASH * real / SHUTTER_FLASH_TIME)
	if _warm != null:
		_warm.modulate.a = minf(1.0, _warm.modulate.a + real / WARM_FADE_IN)
	step_bail_hold(real, Input.is_physical_key_pressed(BAIL_KEY))
	director.step(real, _aim_tier >= AIM_SLOW_MIN_TIER and not rev_up_active and not player.ducking)
	var scale := director.scale()
	AudioServer.playback_speed_scale = scale
	if shutter_frames_left > 0:
		# Hit-stop: the world all but stops; the sound's pitch is left alone so the click is clean.
		shutter_frames_left -= 1
		Engine.time_scale = SHUTTER_STOP_SCALE
	else:
		Engine.time_scale = scale


## The shutter: freeze the world for a few frames, flash white, click. The recoil of the shot.
func shutter() -> void:
	shutter_frames_left = SHUTTER_FRAMES
	_flash.color.a = SHUTTER_FLASH
	if _shutter_player == null and ResourceLoader.exists(SHUTTER_SFX):
		_shutter_player = AudioStreamPlayer.new()
		_shutter_player.stream = load(SHUTTER_SFX)
		_shutter_player.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
		add_child(_shutter_player)
	if _shutter_player != null:
		_shutter_player.play()


func _restore_time() -> void:
	Engine.time_scale = 1.0
	AudioServer.playback_speed_scale = 1.0


func _exit_tree() -> void:
	_restore_time()


func _physics_process(delta: float) -> void:
	if _chat != null:
		_chat.tick(delta)
	subtitles.tick(delta)
	if not run_active:
		_step_coast(delta)
		return
	if rev_up_active:
		_step_rev_up(delta)
	else:
		elapsed = minf(route_def.duration, elapsed + delta)
	if finale_active:
		finale_left = maxf(0.0, finale_left - delta)
		if finale_left <= 0.0:
			_end_run()
			return
	_iframe = max(0.0, _iframe - delta)
	_update_shake(delta)

	if not rev_up_active:
		grazes.tick(delta)

	# --- passive filming ---
	var target = _film_target()
	if player.ducking or rev_up_active:
		target = null   # ducking suspends filming
	var tier := 0
	var mult := 1.0
	var seen_factor := 1.0
	if target != null:
		tier = int(target.tier)
		mult = _proximity_mult(target)
		seen_factor = fatigue.factor(target.type_name)
		followers += route_def.follow_per_sec * float(target.value) * mult * seen_factor * delta * route_def.follower_mult * finale_bonus()
		footage_by_type[target.type_name] = float(footage_by_type.get(target.type_name, 0.0)) + 1.0
		# Donations are stochastic but driven by follower count.
		money += followers * route_def.donation_rate * delta * rng.randf_range(0.5, 1.5) * route_def.money_mult
		footage_by_type["_donations"] = float(footage_by_type.get("_donations", 0.0)) + 1.0

	fatigue.step(delta, str(target.type_name) if target != null else "")
	_aim_tier = tier
	_film_mult = mult
	_seen_it = target != null and fatigue.seen_it(target.type_name)

	var vig_target: float = VIG_LOCK if tier > 0 else VIG_BASE
	_vig = lerp(_vig, vig_target, clamp(VIG_RATE * delta, 0.0, 1.0))
	vignette.material.set_shader_parameter("intensity", _vig)

	# --- camera snap (back thumb button, or Q): big follower burst on a good target ---
	if _snap_cd > 0.0:
		_snap_cd = max(0.0, _snap_cd - delta)
	var snap_down := Input.is_mouse_button_pressed(MOUSE_BUTTON_XBUTTON1) \
		or Input.is_physical_key_pressed(KEY_Q)
	var good_snap: bool = not rev_up_active and target != null and tier >= SNAP_MIN_TIER and _snap_cd <= 0.0
	if snap_down and not _snap_prev and good_snap:
		var burst: float = SNAP_BURST * mult * seen_factor * route_def.follower_mult * finale_bonus()
		followers += burst
		snap_count += 1
		if best_snap.is_empty() or burst > float(best_snap.followers):
			best_snap = {"type": str(target.type_name), "followers": burst}
		fatigue.add_snap(target.type_name)
		_snap_cd = SNAP_COOLDOWN
		snap_toast.modulate.a = 1.0
		shutter()
	_snap_prev = snap_down
	snap_toast.modulate.a = lerp(snap_toast.modulate.a, (1.0 if good_snap else 0.0), clamp(6.0 * delta, 0.0, 1.0))
	cooldowns.set_cooldowns(_snap_cd, SNAP_COOLDOWN, player._dash_cd, player.dash_cooldown)

	_update_hud(mult)


func _reticle_half() -> Vector2:
	var w: float = RETICLE_W_ZOOM if _zoom else RETICLE_W
	return Vector2(w * 0.5, (w / (16.0 / 9.0)) * 0.5)


## Returns the point of interest whose screen position falls inside the
## viewfinder rectangle, or null.
func _film_target():
	_sample_bend()
	var half := _reticle_half()
	var best = null
	var best_d := INF
	for n in get_tree().get_nodes_in_group("interest"):
		if not (n is Area3D) or not n.visible:
			continue
		var gp: Vector3 = bend.visual(n.global_position)
		if cam.is_position_behind(gp):
			continue
		var sp := cam.unproject_position(gp)
		if abs(sp.x - _reticle_pos.x) <= half.x and abs(sp.y - _reticle_pos.y) <= half.y:
			var d := sp.distance_to(_reticle_pos)
			if d < best_d:
				best_d = d
				best = n
	return best


func _proximity_mult(target) -> float:
	var d := cam.global_position.distance_to(target.global_position)
	var t: float = clamp((FAR_DIST - d) / (FAR_DIST - NEAR_DIST), 0.0, 1.0)
	return 1.0 + (MAX_MULT - 1.0) * t


## A hit costs a shield. The last one makes the MC call it: the burning finale. Once a finale is
## on, hits still blink the rig and flash the shields, but cost nothing.
func on_player_hit() -> void:
	if not run_active or rev_up_active or _iframe > 0.0:
		return
	_iframe = IFRAMES
	player.start_invuln(IFRAMES)
	_flash_shields()
	if finale_active:
		return
	shields = maxi(0, shields - 1)
	if shields <= 0:
		bail_progress = clampf(elapsed / route_def.duration, 0.0, 1.0)
		start_finale("bailed")


## The early bail-out: `held` real seconds of the key fill the ring; a full ring turns back.
## It cannot start in the rev-up or once a finale is on (letting go resets it).
func step_bail_hold(real: float, held: bool) -> void:
	if not run_active or rev_up_active or finale_active:
		held = false
	bail_hold = bail_hold + real if held else 0.0
	bail_ring.set_progress(bail_hold / maxf(route_def.early_hold, 0.01))
	if bail_hold >= route_def.early_hold:
		bail_hold = 0.0
		bail_ring.set_progress(0.0)
		start_finale("early")


func _on_route_time_up() -> void:
	start_finale("complete")


## Starts the last seconds of the run. "bailed" (shields gone) and "complete" (route time up)
## get finale_seconds at slow-motion tier 3; "bailed" also burns and pays finale_mult.
## "early" (the player turned back) gets early_seconds at full speed. Only one finale per run.
func start_finale(kind: String) -> void:
	if not run_active or finale_active or rev_up_active:
		return
	outcome = kind
	finale_active = true
	finale_burning = kind == "bailed"
	finale_length = route_def.early_seconds if kind == "early" else route_def.finale_seconds
	finale_left = finale_length
	run_timer.stop()
	if kind != "early":
		director.start_finale(route_def.finale_scale, route_def.finale_ease)
	if finale_burning:
		_ignite()
	line_set = BailOutLines.pick(kind, bail_progress, followers, route_def.typical_followers)
	subtitles.start(BailOutLines.lines(line_set), finale_length)
	finale_started.emit(kind)


## Filming and snaps pay this much more right now (grazes never do).
func finale_bonus() -> float:
	return route_def.finale_mult if finale_burning else 1.0


func _ignite() -> void:
	_fire = RigFire.new()
	player.add_child(_fire)
	var grad := Gradient.new()
	grad.set_color(0, Color(WARM_COLOR.r, WARM_COLOR.g, WARM_COLOR.b, 0.0))
	grad.set_color(1, WARM_COLOR)
	grad.add_point(0.55, Color(WARM_COLOR.r, WARM_COLOR.g, WARM_COLOR.b, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	_warm = TextureRect.new()
	_warm.texture = tex
	_warm.stretch_mode = TextureRect.STRETCH_SCALE
	_warm.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_warm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_warm.set_anchors_preset(Control.PRESET_FULL_RECT)
	_warm.modulate.a = 0.0
	$HUD.add_child(_warm)
	$HUD.move_child(_warm, vignette.get_index() + 1)


## After the run the rig rolls on and slows to a stop under the card.
func _step_coast(delta: float) -> void:
	if _coast <= 0.0:
		return
	_coast = move_toward(_coast, 0.0, COAST_DECEL * delta)
	player.position.z -= _coast * delta


func _flash_shields() -> void:
	shields_label.modulate = Color(1.0, 0.3, 0.3)
	await get_tree().create_timer(0.25).timeout
	shields_label.modulate = Color(1, 1, 1)


func _update_hud(mult: float) -> void:
	points_label.text = "Followers: %d" % int(followers)
	money_label.text = "$%d" % int(money)
	shields_label.text = "Shields: %d" % shields
	speed_label.text = "%d m/s   x%.1f" % [int(player.speed), mult]
	# The timer is held until the rev-up ends: show the full run time meanwhile.
	# In a finale the timer counts down its last seconds.
	var t := int(ceil(route_def.duration if rev_up_active else (finale_left if finale_active else run_timer.time_left)))
	time_label.text = "%02d:%02d" % [int(t / 60.0), t % 60]
	if _debug_label != null:
		_debug_label.text = "%s | %s | %.1f / %.1fs | intensity %.2f | bend %s" % [
			route_def.zone_id, route_def.tier, elapsed, route_def.duration, intensity(),
			"on" if route_def.bend_scale != 0.0 else "off"]


## Stops the run: the world freezes (spawner and hazards), the rig coasts, time goes back to
## normal. Normally the finale's end calls it; tests call it directly to end a run at once.
func _end_run() -> void:
	if not run_active:
		return
	if outcome == "":
		outcome = "bailed" if shields <= 0 else "complete"
	run_active = false
	finale_active = false
	rev_up_active = false
	player.rev_up = false
	_coast = player.speed
	$Spawner.process_mode = Node.PROCESS_MODE_DISABLED
	director.reset()
	shutter_frames_left = 0
	_restore_time()
	cam.h_offset = 0.0
	cam.v_offset = 0.0
	run_timer.stop()
	player.alive = false
	reticle.set_state(Vector2(-1000, -1000), 0, 1.0, RETICLE_W, false)
	vignette.material.set_shader_parameter("intensity", VIG_BASE)
	points_label.text = "Followers: %d" % int(followers)
	money_label.text = "$%d" % int(money)
	shields_label.text = "Shields: %d" % shields
	speed_label.text = ""
	time_label.text = "00:00"
	snap_toast.modulate.a = 0.0
	card.show_result({
		"outcome": outcome,
		"followers": int(followers),
		"money": int(money),
		"grazes": graze_count,
		"best_snap": best_snap,
		"debug": OS.is_debug_build(),
	})
	run_ended.emit()


## What the segment reports: {outcome, followers, money, grazes, snaps, finale}.
func result() -> Dictionary:
	return {
		"outcome": outcome,
		"followers": int(followers),
		"money": int(money),
		"grazes": graze_count,
		"snaps": snap_count,
		"finale": finale_burning,
	}
