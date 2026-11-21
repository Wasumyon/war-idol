extends Node3D
class_name BattlePocket
## A battle on one side of the road: two opposing fighters, at a random spacing,
## trading fire. Some advance; some hold.
##
## The kill lands in frame. Ordinary hits only wear the fighters down to 1 HP; the deciding
## shot is held until the pocket is KILL_ANGLE_MIN..KILL_ANGLE_MAX degrees off the road ahead
## (the camera's half-angle is about 55 degrees), then the winner fires it. The timing follows
## the rig's distance, so it holds at base and at boost speed. A pocket the rig has already
## passed the band of (a dash, a very short approach) is decided at once, so nothing hangs.

const KILL_ANGLE_MIN := 28.0   # the band is 25-45; the pick stays inside it with margin
const KILL_ANGLE_MAX := 40.0
const BAND_LOW := 25.0
const BAND_HIGH := 45.0
const WIND_DOWN := 3.0 # seconds after the deciding shot until the pocket is gone

@export var min_spread := 12.0
@export var max_spread := 34.0
@export var fighter_hp := 5
@export var approach_chance := 0.5

var rng: RandomNumberGenerator
var kill_angle := 34.0 # degrees off the road ahead at which the deciding shot lands
var kill_fired := false

var _player: Node3D
var _loser: Fighter
var _winner: Fighter
var _prev_angle := -1.0
var _after_kill := 0.0


func _ready() -> void:
	add_to_group("pocket")
	_player = get_tree().get_first_node_in_group("player")
	var spread := rng.randf_range(min_spread, max_spread) if rng != null else randf_range(min_spread, max_spread)

	var a := Fighter.new()
	a.rng = rng
	a.team = 0
	a.team_color = Color(0.62, 0.66, 0.38)   # pale olive: spectacle stays off magenta and cyan
	a.hp = fighter_hp
	var a_roll := rng.randf() if rng != null else randf()
	a.behavior = Fighter.Behavior.APPROACH if a_roll < approach_chance else Fighter.Behavior.HOLD
	add_child(a)
	a.position = Vector3(-spread * 0.5, 2.0, 0)

	var b := Fighter.new()
	b.rng = rng
	b.team = 1
	b.team_color = Color(1.0, 0.5, 0.2)
	b.hp = fighter_hp
	var b_roll := rng.randf() if rng != null else randf()
	b.behavior = Fighter.Behavior.APPROACH if b_roll < approach_chance else Fighter.Behavior.HOLD
	add_child(b)
	b.position = Vector3(spread * 0.5, 2.0, 0)

	a.target = b
	b.target = a

	# Who loses, and the angle at which they do.
	var loser_roll := rng.randf() if rng != null else randf()
	_loser = a if loser_roll < 0.5 else b
	_winner = b if _loser == a else a
	kill_angle = rng.randf_range(KILL_ANGLE_MIN, KILL_ANGLE_MAX) if rng != null \
		else randf_range(KILL_ANGLE_MIN, KILL_ANGLE_MAX)
	a.spared = true
	b.spared = true
	_loser.doomed = true


## Degrees between the road ahead and the line from the rig to this point.
## 0 = dead ahead, 90 = abeam, beyond 90 = already passed.
static func angle_off_axis(player_pos: Vector3, point: Vector3) -> float:
	var ahead := player_pos.z - point.z
	return rad_to_deg(atan2(absf(point.x - player_pos.x), ahead))


func _physics_process(delta: float) -> void:
	if kill_fired:
		_wind_down(delta)
		return
	if _player == null:
		return
	if not is_instance_valid(_loser):
		kill_fired = true # a shoulder sweep got there first: nothing left to decide
		return
	var angle := angle_off_axis(_player.global_position, _loser.global_position)
	var rate := 0.0
	if _prev_angle >= 0.0 and delta > 0.0:
		rate = maxf(0.0, (angle - _prev_angle) / delta)
	_prev_angle = angle
	var flight := 0.0
	if is_instance_valid(_winner):
		flight = _winner.global_position.distance_to(_loser.global_position) / _winner.tracer_speed
	var gap := kill_angle - angle
	# The deciding shot flies for a moment, so fire it early by the angle the rig sweeps meanwhile.
	_loser.kill_eta = INF if rate <= 0.001 else maxf(0.0, gap / rate)
	if gap <= rate * flight:
		_fire_deciding_shot()


func _fire_deciding_shot() -> void:
	kill_fired = true
	if is_instance_valid(_winner):
		var t := Tracer.new()
		add_child(t)
		t.global_position = _winner.global_position
		t.target = _loser
		t.speed = _winner.tracer_speed
		t.team_color = _winner.team_color
		t.lethal = true
	else:
		_loser.take_hit(true)


## After the deciding shot the winner flies off and the pocket ends, so a lull can have its next
## battle soon instead of waiting for the rig to pass the leftovers.
func _wind_down(delta: float) -> void:
	_after_kill += delta
	if is_instance_valid(_winner) and _after_kill > 1.2:
		_winner.global_position += Vector3(signf(_winner.global_position.x - _player_x()) * 14.0, 6.0, 0.0) * delta
	if _after_kill >= WIND_DOWN:
		queue_free()


func _player_x() -> float:
	return _player.global_position.x if _player != null else 0.0
