extends "res://tests/tunnel_test.gd"
## Ticket 011 part B: vent worms drip blood only while dormant / grown, never lit or lunging.
## Builds the nodes directly (no chamber); drop positions are a function of the node's _time.

const VENT := preload("res://minigames/tunnel/scripts/passage_vent.gd")
const LUNGER := preload("res://minigames/tunnel/scripts/vent_lunger.gd")


func _ready() -> void:
	# ---- passage vent: drips only while DORMANT
	var vent: Node2D = VENT.new()
	add_child(vent)
	await get_tree().process_frame
	ok(vent.drip_enabled, "grate: drip_enabled defaults on")
	ok(vent.drip_color.is_equal_approx(Color(0.45, 0.02, 0.04)), "grate: default drop colour")
	ok(vent.drip_interval == Vector2(1.0, 2.5), "grate: default interval 1-2.5 s")
	ok(vent.phase == vent.Phase.DORMANT and vent.is_dripping(), "dormant vent is dripping")
	ok(_max_drops(vent) == 1, "dormant vent shows a drop at some moment")
	ok(_drop_fraction(vent) < 0.9, "dormant vent: drops come and go, not constant")
	for ph: int in [vent.Phase.WARNING, vent.Phase.EXPOSED, vent.Phase.COOLDOWN]:
		vent.phase = ph
		ok(not vent.is_dripping() and _max_drops(vent) == 0, "vent does not drip in phase %d" % ph)
	vent.phase = vent.Phase.DORMANT
	vent.extension = 0.5
	ok(_max_drops(vent) == 0, "no drops while the worm is out")
	vent.extension = 0.0
	vent.drip_enabled = false
	ok(_max_drops(vent) == 0, "drip_enabled off: no drops")
	vent.queue_free()

	# ---- chamber-0 style lunger: drips whenever it is not lunging
	var lunger: Node2D = LUNGER.new()
	add_child(lunger)
	await get_tree().process_frame
	ok(_max_drops(lunger) == 1, "lunger drips at rest")
	lunger.strike()
	await get_tree().process_frame
	ok(not lunger.is_dripping() and _max_drops(lunger) == 0, "lunger does not drip while lunging")
	lunger.queue_free()

	finish()


## Highest drop count over 10 s of drop time.
func _max_drops(n: Node) -> int:
	var best: int = 0
	for i: int in 100:
		best = maxi(best, n.drip_count_at(float(i) * 0.1))
	return best


func _drop_fraction(n: Node) -> float:
	var on: int = 0
	for i: int in 100:
		on += n.drip_count_at(float(i) * 0.1)
	return float(on) / 100.0
