class_name TimeDirector extends RefCounted
## The runner's slow motion: three tiers, never stacked, the strongest (slowest) one wins.
##   1. Close call: a graze. About CLOSE_HOLD seconds at CLOSE_SCALE speed, then easing back over
##      CLOSE_EASE. A cooldown (CLOSE_COOLDOWN, from the start of one) stops a run full of grazes
##      from being one long slow-motion run.
##   2. Aiming: the viewfinder held on a big subject (tier 3 or 4). Gentle: ease to AIM_SCALE
##      (the design doc says 50%, which is too strong for something this common), for at most
##      AIM_MAX seconds at a time, then ease back; the aim has to leave the subject before it
##      can slow time again. It also pushes the camera in a little (`push_in()`).
##   3. The finale: `start_finale()` eases `finale_scale` down and holds it until reset().
## All times here are REAL seconds (run.gd feeds it real frame time), so the cursor, the
## viewfinder and the HUD never feel slowed. The world's speed is `scale()`.

const CLOSE_SCALE := 0.3
const CLOSE_HOLD := 0.25
const CLOSE_EASE := 0.2
const CLOSE_COOLDOWN := 2.0

const AIM_SCALE := 0.7
const AIM_MAX := 1.5
const AIM_IN_RATE := 3.0   # per second: how fast the aim slow-down eases in
const AIM_OUT_RATE := 2.5
const AIM_PUSH_IN := 0.06  # fraction the field of view narrows at full aim slow-down

var finale_scale := 1.0    # tier 3: 1.0 = off. start_finale() eases it down and holds it.

var _finale_target := 1.0
var _finale_rate := 0.0

var _close_t := 1.0e9      # seconds since the last close call began
var _cooldown := 0.0
var _aim_k := 0.0          # 0 = off, 1 = fully eased in
var _aim_held := 0.0
var _aim_locked := false


## Starts a close call unless one is cooling down. Returns whether it started.
func trigger_close_call() -> bool:
	if _cooldown > 0.0:
		return false
	_close_t = 0.0
	_cooldown = CLOSE_COOLDOWN
	return true


## Tier 3, the finale: eases the world to `target` over `ease` real seconds and holds it there
## until reset(). It wins over tiers 1 and 2 only while it is the slowest (scale() takes the min).
func start_finale(target: float, ease: float) -> void:
	_finale_target = target
	_finale_rate = absf(finale_scale - target) / maxf(ease, 0.001)


func step(real_delta: float, aiming: bool) -> void:
	finale_scale = move_toward(finale_scale, _finale_target, _finale_rate * real_delta) if _finale_rate > 0.0 else finale_scale
	_close_t += real_delta
	_cooldown = maxf(0.0, _cooldown - real_delta)
	if aiming:
		if not _aim_locked:
			_aim_held += real_delta
			if _aim_held >= AIM_MAX:
				_aim_locked = true
	else:
		_aim_held = 0.0
		_aim_locked = false
	var want := 1.0 if aiming and not _aim_locked else 0.0
	var rate := AIM_IN_RATE if want > _aim_k else AIM_OUT_RATE
	_aim_k = move_toward(_aim_k, want, rate * real_delta)


func close_call_scale() -> float:
	if _close_t < CLOSE_HOLD:
		return CLOSE_SCALE
	if _close_t < CLOSE_HOLD + CLOSE_EASE:
		var k := (_close_t - CLOSE_HOLD) / CLOSE_EASE
		return lerpf(CLOSE_SCALE, 1.0, k * k * (3.0 - 2.0 * k))
	return 1.0


func aim_scale() -> float:
	return lerpf(1.0, AIM_SCALE, _aim_k * _aim_k * (3.0 - 2.0 * _aim_k))


## The world's speed now: the slowest tier, never the product of two.
func scale() -> float:
	return minf(finale_scale, minf(close_call_scale(), aim_scale()))


## Which tier is setting the speed (1, 2 or 3), or 0 at full speed.
func active_tier() -> int:
	var s := scale()
	if s >= 0.999:
		return 0
	if is_equal_approx(s, finale_scale):
		return 3
	if is_equal_approx(s, close_call_scale()):
		return 1
	return 2


func close_call_cooldown() -> float:
	return _cooldown


## How far the camera pushes in: 0 to 1.
func push_in() -> float:
	return _aim_k


func reset() -> void:
	_close_t = 1.0e9
	_cooldown = 0.0
	_aim_k = 0.0
	_aim_held = 0.0
	_aim_locked = false
	finale_scale = 1.0
	_finale_target = 1.0
	_finale_rate = 0.0
