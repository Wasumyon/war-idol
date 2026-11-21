extends "res://tests/tunnel_test.gd"
## Draw order in chambers 2 and 3: backdrop < guard (body + beam glows) < cover < player
## (hidden or not), with the guard's "?"/"!" label above the cover. Also checks that the
## guards' lamps cannot light the cover's face.

const CH2 := "res://minigames/tunnel/scenes/chambers/chamber_2.tscn"
const CH3 := "res://minigames/tunnel/scenes/chambers/chamber_3.tscn"


## The z a CanvasItem draws at: its own z_index plus its ancestors', up to the first
## ancestor-or-self with z_as_relative off.
func eff_z(n: CanvasItem) -> int:
	var z: int = 0
	var cur: Node = n
	while cur is CanvasItem:
		var ci := cur as CanvasItem
		z += ci.z_index
		if not ci.z_as_relative:
			break
		cur = cur.get_parent()
	return z


func polys_under(root: Node) -> Array[Polygon2D]:
	var out: Array[Polygon2D] = []
	for c: Node in root.find_children("*", "Polygon2D", true, false):
		out.append(c as Polygon2D)
	return out


func check_chamber(label: String, path: String, cover_of: Callable) -> void:
	await load_chamber(path)
	var cover: Array[Polygon2D] = cover_of.call(sc)
	var guards: Array[Node] = get_tree().get_nodes_in_group("guard")
	ok(guards.size() >= 1, label + ": has guards")
	ok(cover.size() > 0, label + ": has cover polygons")
	var cover_max: int = -999
	var cover_min: int = 999
	for poly: Polygon2D in cover:
		var z: int = eff_z(poly)
		cover_max = maxi(cover_max, z)
		cover_min = mini(cover_min, z)
		ok(poly.light_mask & 2 != 0 and poly.light_mask & 1 == 0, label + ": " + poly.name + " is on light bit 2 only")
	for g: Node in guards:
		var guard := g as EnemyGuard
		var parts: Array[CanvasItem] = [guard, guard.get_node("Visual/Sprite"),
				guard.get_node("OuterGlow"), guard.get_node("InnerGlow")]
		for part: CanvasItem in parts:
			ok(eff_z(part) < cover_min, "%s: %s/%s draws behind all cover" % [label, guard.name, part.name])
		var tag: CanvasItem = guard.get_node("Alert")
		ok(eff_z(tag) > cover_max, label + ": " + guard.name + " ?/! draws above the cover")
		for lname: String in ["LanternLight", "BeamLight"]:
			var light := guard.get_node(lname) as PointLight2D
			for poly: Polygon2D in cover:
				ok(light.range_item_cull_mask & poly.light_mask == 0,
						"%s: %s/%s skips %s" % [label, guard.name, lname, poly.name])
	ok(is_instance_valid(p), label + ": player exists")
	ok(eff_z(p) > cover_max, label + ": standing player draws in front of the cover")
	p.set_hidden(true)
	ok(eff_z(p) > cover_max, label + ": hidden player draws in front of the cover")
	p.set_hidden(false)


func chamber3_cover(room: Node) -> Array[Polygon2D]:
	# All five pillars (the Pillars node also holds the doorway and walls).
	var out: Array[Polygon2D] = []
	for i: int in 5:
		for n: String in ["Pillar%d", "PillarLit%d", "PillarBase%d", "PillarBand%d"]:
			out.append(room.get_node("Pillars/" + (n % i)) as Polygon2D)
	return out


func chamber2_cover(room: Node) -> Array[Polygon2D]:
	# Everything under Cover: the hide pillar at x 1155-1285, the other pillars, the crates.
	return polys_under(room.get_node("Cover"))


func _ready() -> void:
	await start_segment()
	await check_chamber("chamber 3", CH3, chamber3_cover)
	await check_chamber("chamber 2", CH2, chamber2_cover)
	var names: Array[String] = []
	for poly: Polygon2D in chamber2_cover(sc):
		names.append(String(poly.name))
	ok("Pillar2" in names and "PillarFace2" in names, "chamber 2: hide pillar is cover")
	ok("Crates" in names and "CrateTop" in names, "chamber 2: crates are cover")
	ok(sc.get_node("Backdrop").find_child("Pillar2", true, false) == null, "chamber 2: no pillar left in the backdrop")
	finish()
