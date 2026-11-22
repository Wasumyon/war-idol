class_name GrazeTracker extends Node
## Grazes: the skill layer. Passing very close to a hazard without being hit pays a burst of
## followers, more the closer it came, and grazes within CHAIN_WINDOW of each other build a chain.
##   - CAR graze: a dodge shot (magenta) or an obstacle passes within CAR_LIMIT of the car's
##     hitbox (surface to surface) without touching it.
##   - DUCK graze: a duck threat (bolt, laser, beam, blast) passes over a ducked filmer within
##     DUCK_LIMIT. The gap is from the threat's underside to the ducked streamer's centre line.
##   - Overhead shots (the pale streaks) never graze: they always miss.
## Each thing grazes at most once, when its centre passes the rig. The gap is measured in metres
## on the road (never in slowed time), so slow motion cannot inflate the pay.
## Run it from run.gd's physics step; `tick(delta)` is what tests call too.

signal grazed(info: Dictionary) # {gap, kind, side, chain, followers, node}

const CAR_LIMIT := 1.2
const DUCK_LIMIT := 0.6
const BASE_PAY := 60.0       # followers for a graze at the limit, before the bonuses
const CLOSE_BONUS := 2.0     # at gap 0 the pay is (1 + this) times the base
const CHAIN_WINDOW := 2.0    # seconds (run time) between grazes that still chain
const CHAIN_STEP := 0.4      # each link in the chain adds this to the multiplier
const CHAIN_CAP := 3.0       # the chain multiplier tops out here
const Z_MARGIN := 2.0        # how far beyond overlap in z a thing is measured

var player: Node3D
var chain := 0
var count := 0
var _clock := 0.0
var _last_graze := -1.0e9
var _seen := {}   # instance id -> {armed, gap, hit, done}


## Followers for a graze at `gap` metres inside `limit`, link number `link` of the chain.
static func pay(gap: float, limit: float, link: int) -> float:
	var close := 1.0 + CLOSE_BONUS * (1.0 - clampf(gap / limit, 0.0, 1.0))
	return BASE_PAY * close * chain_mult(link)


static func chain_mult(link: int) -> float:
	return minf(CHAIN_CAP, 1.0 + CHAIN_STEP * float(maxi(link, 1) - 1))


func tick(delta: float) -> void:
	_clock += delta
	if player == null or not player.alive:
		return
	var live := {}
	for n in _candidates():
		live[n.get_instance_id()] = true
		_track(n)
	for id in _seen.keys():
		if not live.has(id):
			_seen.erase(id)


func _candidates() -> Array[Node3D]:
	var out: Array[Node3D] = []
	var tree := get_tree()
	for n in tree.get_nodes_in_group("hazard"):
		if n is Hazard and not n.overhead and not n.is_queued_for_deletion():
			out.append(n)
	for n in tree.get_nodes_in_group("obstacle"):
		if not n.is_queued_for_deletion():
			out.append(n)
	for n in tree.get_nodes_in_group("filmer"):
		if n is Node3D and not n.is_queued_for_deletion():
			out.append(n)
	return out


## The centre and half size of a thing's collision shape, or an empty dictionary.
static func box_of(n: Node) -> Dictionary:
	for c in n.get_children():
		if c is CollisionShape3D and c.shape != null:
			var h := Vector3.ZERO
			if c.shape is BoxShape3D:
				h = (c.shape as BoxShape3D).size * 0.5
			elif c.shape is SphereShape3D:
				var r := (c.shape as SphereShape3D).radius
				h = Vector3(r, r, r)
			else:
				return {}
			return {"c": c.global_position, "h": h}
	return {}


## The distance in x and y between two boxes (0 when they overlap that way).
static func xy_gap(a: Dictionary, b: Dictionary) -> float:
	var dx := maxf(0.0, absf(a.c.x - b.c.x) - (a.h.x + b.h.x))
	var dy := maxf(0.0, absf(a.c.y - b.c.y) - (a.h.y + b.h.y))
	return sqrt(dx * dx + dy * dy)


func _car_box() -> Dictionary:
	return box_of(player.get_node("Hitbox"))


## The ducked filmer is a point on the streamer's centre line; the threat's gap is measured to it.
func _filmer_point() -> Vector3:
	return (player.get_node("StreamHit") as Node3D).global_position


func _track(n: Node3D) -> void:
	var id := n.get_instance_id()
	var s: Dictionary = _seen.get(id, {"armed": false, "gap": INF, "hit": false, "done": false})
	_seen[id] = s
	if s.done:
		return
	var duck := n.is_in_group("filmer")
	var box := box_of(n)
	if box.is_empty():
		return
	var dz: float = n.global_position.z - player.global_position.z
	if dz < 0.0:
		s.armed = true
	if dz < 0.0 or not s.armed:
		_measure(s, n, box, dz, duck)
		return
	# Its centre has just passed the rig: score it.
	s.done = true
	_measure(s, n, box, dz, duck)
	var limit := DUCK_LIMIT if duck else CAR_LIMIT
	if s.hit or s.gap > limit:
		return
	_award(n, s.gap, duck)


func _measure(s: Dictionary, n: Node3D, box: Dictionary, dz: float, duck: bool) -> void:
	if duck:
		var near: bool = absf(dz) <= box.h.z + 0.45 + Z_MARGIN
		if not near:
			return
		if not player.ducking:
			s.hit = true   # standing in the way of a duck threat
			return
		var p := _filmer_point()
		var below: float = (box.c.y - box.h.y) - p.y
		var dx := maxf(0.0, absf(box.c.x - p.x) - box.h.x)
		s.gap = minf(s.gap, sqrt(dx * dx + maxf(0.0, below) * maxf(0.0, below)))
		if below <= 0.0 and dx <= 0.0:
			s.hit = true   # the threat is level with the filmer: not a pass-over
		return
	var car := _car_box()
	if car.is_empty():
		return
	if absf(dz) > box.h.z + car.h.z + Z_MARGIN:
		return
	var gap := xy_gap(box, car)
	if gap <= 0.0 and absf(dz) <= box.h.z + car.h.z:
		s.hit = true
	s.gap = minf(s.gap, gap)


func _award(n: Node3D, gap: float, duck: bool) -> void:
	if _clock - _last_graze <= CHAIN_WINDOW:
		chain += 1
	else:
		chain = 1
	_last_graze = _clock
	count += 1
	var limit := DUCK_LIMIT if duck else CAR_LIMIT
	var side := 1 if n.global_position.x >= player.global_position.x else -1
	grazed.emit({"gap": gap, "kind": "duck" if duck else "car", "side": side, "chain": chain,
		"followers": pay(gap, limit, chain), "node": n})
