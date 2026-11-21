class_name VentLunger
extends Node2D
## A vent worm living behind the back wall of the shaft, like a grate eel. It knocks behind
## the grate as he falls toward it, then pops a short way out *toward the screen*, snaps its
## plume-jaws a couple of times and ducks back in, a moment too late: he's already fallen past.
## Harmless; foreshadowing for the Ch 5 vent.
##
## Node origin = the hole in the back wall. The hole and grate are drawn in the world
## (in the dark); the lunging body is drawn on its own CanvasLayer above the world so it
## reads as close to the camera, with its own light level.

@export var hole_radius: float = 20.0
## Radius on screen of the worm's head when fully out (a little bigger than the hole: it's
## only poking a short way toward you).
@export var tip_radius: float = 30.0
## How much the lunge drifts away from the screen centre as it nears the camera (0 = straight at you).
@export var drift: float = 0.0
## Brightness of the nearest part of the body (it isn't under the room's darkness).
@export var near_brightness: float = 0.5
@export var random_seed: int = 3
## Blood drips from the grate's lower lip while the worm is not lunging (ticket 011).
@export var drip_enabled: bool = true
## Seconds between drops at this grate: (min, max), picked once from random_seed.
@export var drip_interval: Vector2 = Vector2(1.0, 2.5)
@export var drip_color: Color = Color(0.45, 0.02, 0.04)

## 0 = inside the wall, 1 = fully lunged at the camera.
var extension: float = 0.0
## 0..1 grate rattle while it knocks.
var rattle: float = 0.0
## 0..1 how far its plume-jaws are open (it snaps them while it's out).
var jaws: float = 0.0

var _time: float = 0.0
var _layer: CanvasLayer
var _body: Node2D
var _tween: Tween
var _phase: float = 0.0
var _stain: float = 0.0  # 0..1, the dark stain below the hole
var _drip_hl: Node2D
var _lip_x: PackedFloat32Array = PackedFloat32Array()
var _drip_period: float = 1.8
var _drip_offset: float = 0.0

const DRIP_SWELL: float = 0.55
const DRIP_FALL: float = 34.0
const DRIP_GRAVITY: float = 520.0
const DRIP_HIGHLIGHT: Color = Color(1.0, 0.5, 0.45, 0.9)
const BONE: Color = Color(0.90, 0.87, 0.80)
const PLUME: Color = Color(0.72, 0.07, 0.10)
const MAW: Color = Color(0.12, 0.02, 0.03)


func _ready() -> void:
	add_to_group("vent_lungers")
	_phase = float(random_seed) * 1.7
	_layer = CanvasLayer.new()
	_layer.layer = 5  # above the world, under the HUD vignette
	_layer.follow_viewport_enabled = true
	add_child(_layer)
	_body = Node2D.new()
	_body.draw.connect(_draw_lunge)
	_layer.add_child(_body)
	_setup_drips()


func _process(delta: float) -> void:
	_time += delta
	rattle = move_toward(rattle, 0.0, delta * 2.5)
	_stain = move_toward(_stain, 1.0 if is_dripping() else 0.0, delta * (0.12 if is_dripping() else 0.25))
	queue_redraw()
	_body.queue_redraw()
	if _drip_hl:
		_drip_hl.queue_redraw()


## Thumping behind the grate; the plumes peek out of the hole.
func knock(strength: float = 1.0) -> void:
	rattle = clampf(0.6 + 0.4 * strength, 0.0, 1.0)
	_go([[0.25, 0.08], [0.0, 0.16], [0.0, 0.1], [0.35, 0.07], [0.0, 0.2]])


## Pops out at the camera, snaps twice, ducks back into the grate.
func strike() -> void:
	rattle = 1.0
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "extension", 1.0, 0.11)
	_tween.parallel().tween_property(self, "jaws", 1.0, 0.11)
	_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i: int in 2:
		_tween.tween_property(self, "jaws", 0.0, 0.07)  # snap
		_tween.tween_property(self, "jaws", 1.0, 0.12)
	_tween.tween_property(self, "jaws", 0.0, 0.07)
	_tween.tween_interval(0.08)
	_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_property(self, "extension", 0.0, 0.22)


func _go(steps: Array) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	for s: Array in steps:
		_tween.tween_property(self, "extension", s[0], s[1])


# ---- blood drips (ticket 011). Stateless: a drop's place is a function of time.
func _setup_drips() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = random_seed * 31 + 5
	var n: int = rng.randi_range(1, 3)  # 1-3 places on the lip where a drop forms
	_lip_x.clear()
	for i: int in n:
		_lip_x.append(rng.randf_range(-0.55, 0.55) * hole_radius)
	_drip_period = rng.randf_range(minf(drip_interval.x, drip_interval.y), maxf(drip_interval.x, drip_interval.y))
	_drip_period = maxf(_drip_period, 0.2)
	_drip_offset = rng.randf() * _drip_period
	if not drip_enabled:
		return
	# Only the highlight ignores the room's darkness; the drop itself stays lit like the grate.
	_drip_hl = Node2D.new()
	var mat: CanvasItemMaterial = CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_drip_hl.material = mat
	_drip_hl.draw.connect(_draw_drip_highlight)
	add_child(_drip_hl)


## Subclasses gate the dripping (a passage vent only drips while dormant).
func _drips_allowed() -> bool:
	return extension < 0.02 and (_tween == null or not _tween.is_running())


func is_dripping() -> bool:
	return drip_enabled and _drips_allowed()


## 1 if a drop is hanging or falling at time t (read-only, for tests).
func drip_count_at(t: float) -> int:
	if not is_dripping():
		return 0
	return 1 if _lip_drop(t).z > 0.0 else 0


## (x, y, radius) of the current drop, radius 0 = none.
func _lip_drop(t: float) -> Vector3:
	var s: float = t + _drip_offset
	var cyc: int = int(floor(s / _drip_period))
	var u: float = s - float(cyc) * _drip_period
	var x: float = _lip_x[cyc % _lip_x.size()]
	var y0: float = sqrt(maxf(pow(hole_radius + 4.0, 2.0) - x * x, 0.0)) + 1.0
	if u < DRIP_SWELL:
		var k: float = u / DRIP_SWELL
		return Vector3(x, y0 + 0.8 * k, 0.6 + 1.9 * k)
	var f: float = u - DRIP_SWELL
	var dist: float = 0.5 * DRIP_GRAVITY * f * f
	if dist < DRIP_FALL:
		return Vector3(x, y0 + 0.8 + dist, 2.3)
	return Vector3(x, 0.0, 0.0)


func _draw_drips() -> void:
	if not drip_enabled:
		return
	if _stain > 0.02:
		var stain: Color = drip_color.darkened(0.3)
		stain.a = _stain * 0.85
		for x: float in _lip_x:
			draw_set_transform(Vector2(x, hole_radius + 4.0 + DRIP_FALL + 2.0), 0.0, Vector2(1.0, 0.32))
			draw_circle(Vector2.ZERO, 5.0 + 3.0 * _stain, stain)
		draw_set_transform(Vector2.ZERO)
	if is_dripping():
		var d: Vector3 = _lip_drop(_time)
		if d.z > 0.0:
			draw_circle(Vector2(d.x, d.y), d.z, drip_color)


func _draw_drip_highlight() -> void:
	if not is_dripping():
		return
	var d: Vector3 = _lip_drop(_time)
	if d.z > 1.1:
		_drip_hl.draw_circle(Vector2(d.x - d.z * 0.3, d.y - d.z * 0.3), 0.8, DRIP_HIGHLIGHT)


# ---- the hole in the back wall (in the world, lit like the room)
func _draw() -> void:
	var shake: Vector2 = Vector2(sin(_time * 70.0), cos(_time * 63.0)) * rattle * 4.0
	draw_circle(shake, hole_radius + 9.0, Color(0.16, 0.16, 0.18))
	draw_circle(shake, hole_radius, Color(0.02, 0.02, 0.025))
	# grate bars, bent outward once it has burst through
	var bent: float = clampf(extension * 3.0, 0.0, 1.0)
	for i: int in 3:
		var y: float = (float(i) - 1.0) * hole_radius * 0.55
		var half: float = sqrt(maxf(hole_radius * hole_radius - y * y, 0.0))
		var mid: Vector2 = shake + Vector2(0.0, y - bent * 10.0 * (1.0 - absf(float(i) - 1.0) * 0.5))
		draw_polyline(PackedVector2Array([shake + Vector2(-half, y), mid, shake + Vector2(half, y)]),
				Color(0.32, 0.32, 0.34), 3.0, true)
	draw_arc(shake, hole_radius + 4.0, 0.0, TAU, 28, Color(0.36, 0.36, 0.38), 3.0, true)
	_draw_drips()


# ---- the lunge (on its own layer, so it reads as in front of the back wall)
## Drawn like the side-wall worms' crowns: a tuft of crimson plumes that bursts out of
## the grate, droops a little, and clamps shut into a point when it snaps. No pale disc:
## you only glimpse the pale stalk inside the hole.
func _draw_lunge() -> void:
	if extension < 0.02:
		return
	var hole: Vector2 = global_position
	var lum: float = lerpf(0.3, near_brightness, extension)
	var wob: Vector2 = Vector2(sin(_time * 13.0 + _phase), cos(_time * 11.0 + _phase)) * 1.5 * extension
	var tip: Vector2 = hole + Vector2(0.0, 3.0 * extension) + wob
	# glimpse of the stalk end in the hole
	var bone: Color = BONE * lum * 0.8
	bone.a = 1.0
	_body.draw_circle(tip, hole_radius * 0.38 * extension, bone)
	var open: float = jaws * clampf(extension * 2.0, 0.0, 1.0)
	var reach: float = tip_radius * extension
	var pc: Color = PLUME * (lum * 1.4)
	pc.a = 1.0
	var tipc: Color = PLUME.lightened(0.2) * (lum * 1.4)
	tipc.a = 1.0
	var n: int = 11
	for i: int in n:
		var t: float = float(i) / float(n - 1) * 2.0 - 1.0
		# open: a fan spread wide (heavier toward the bottom, drooping);
		# shut: every plume clamps toward one point straight out at you
		var a: float = PI * 0.5 + t * lerpf(0.25, 2.6, open) + sin(_time * 7.0 + float(i) * 1.3) * 0.08
		var dir: Vector2 = Vector2(cos(a), sin(a) * 0.85)
		var len: float = reach * lerpf(0.45, 1.0, open) * (0.8 + 0.2 * sin(float(i) * 2.1 + _phase))
		var end: Vector2 = tip + dir * len
		var bend: Vector2 = tip + dir.rotated(0.25 * t) * len * 0.55
		_body.draw_polyline(PackedVector2Array([tip, bend, end]), pc, 2.0, true)
		_body.draw_circle(end, 1.8, tipc)
	_body.draw_circle(tip, 2.5 + 2.5 * open, MAW)
