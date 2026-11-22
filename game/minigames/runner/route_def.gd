class_name RouteDef extends Resource
## One stage's tuning, tier bonuses and pacing. A null curve preserves flat intensity.

@export_group("Id")
@export var zone_id := "supply_road"
@export var display_name := "Supply road"

@export_group("Run")
@export var duration := 90.0
@export var start_shields := 3
@export var follow_per_sec := 10.0
@export var donation_rate := 0.004

@export_group("Rev-up")
# Seconds of rev-up before the run: the rig cruises and speeds up, nothing hostile spawns, the
# timer is held. A restart (R) of the same route in the same segment uses the shorter one.
@export var rev_up_first := 8.0
@export var rev_up_restart := 4.0
@export var rev_up_start_speed := 0.4 # fraction of base speed the rig starts at
# Chat lines that scroll during the rev-up (placeholders; Wasu writes the real ones).
@export var rev_up_lines: Array[String] = []
# The visor overlay colour (ROUTE LOCKED, the lane draw-in, the shoulder X's). Phosphor green;
# a setpiece can use an alert colour instead.
@export var lock_color := Color(0.45, 1.0, 0.55)

@export_group("Finale")
# How a run ends (ticket 015). Shields at zero: the MC calls it, the burning finale. The route
# timer running out: the calmer "complete" finale. Holding the bail-out key: a short "early" one.
@export var finale_seconds := 6.0  # world seconds left once the MC calls it (bailed and complete)
@export var finale_scale := 0.8    # slow-motion tier 3: the world's speed through the finale
@export var finale_ease := 0.3     # real seconds to ease into it
@export var finale_mult := 2.0     # filming and snaps pay this much more while the rig burns
@export var early_seconds := 3.0   # the early bail-out's finale: no slow motion, no fire, no bonus
@export var early_hold := 1.0      # real seconds the bail-out key must be held
# A normal full run's followers (measured, ticket 015): above BailOutLines.HUGE_FACTOR times
# this, a burning finale plays the bailed_huge lines.
@export var typical_followers := 20800.0

@export_group("Tier")
@export_enum("easy", "medium", "hard", "premium") var tier: String = "easy"
@export var follower_mult := 1.0
@export var money_mult := 1.0

@export_group("Pacing")
@export var intensity: Curve

@export_group("Road shape")
@export var bend_x: Curve
@export var bend_y: Curve
@export var bend_length := 1200.0
@export var bend_scale := 0.0

@export_group("Look")
@export var sky_texture: Texture2D
@export var far_texture: Texture2D
@export var flat_dark := Color(0.17, 0.12, 0.05)
@export var flat_light := Color(0.52, 0.42, 0.14)
@export var track_color := Color(0.13, 0.11, 0.09)

@export_group("Ground layer")
@export var spawn_ahead := 150.0
@export var row_spacing := 20.0
@export var spawn_chance := 0.9
@export var emitter_chance := 0.3
@export var emitter_min_gap := 55.0
@export var flat_chance := 0.65
# Relative ground-spawn density per lane, left to right (one per lane). Edge
# lanes densest, centre sparsest, so the centre is the safest lane. If the
# count does not match GameState.lane_count, the spawner derives this shape.
@export var lane_weights: Array[float] = [3.0, 2.0, 1.0, 2.0, 3.0]

@export_group("Air layer")
@export var air_interval := 2.0
@export var air_spawn_ahead := 200.0
@export var hover_chance := 0.4
@export var max_hover := 2
# Shot enum value -> relative weight; the four original types are equally likely.
@export var drone_shots: Dictionary = {
	Drone.Shot.ORANGE: 1.0,
	Drone.Shot.YELLOW: 1.0,
	Drone.Shot.CYAN: 1.0,
	Drone.Shot.BEAM: 1.0,
}

@export_group("Battles")
@export var battle_interval := 5.5
# The time between battles is battle_interval times lerp(battle_scale_calm, battle_scale_busy,
# intensity), sampled continuously: lulls (low intensity) get more battles, busy stretches fewer.
@export var battle_scale_calm := 0.3
@export var battle_scale_busy := 2.2
@export var cluster_min := 2
@export var cluster_max := 4
@export var pocket_x := 55.0
@export var cluster_x_spread := 14.0
@export var cluster_z_spread := 28.0
@export var cluster_z_min := 100.0
@export var cluster_z_max := 150.0

@export_group("Lasers")
@export var laser_interval := 7.0 # 0 disables road-wide laser spawns.


@export_group("Shoulder sweeps")
# Seconds between sweeps (about 20-30); 0 turns them off. Lulls bring them sooner (the same lull
# scale as the battles). A sweep is announced sweep_warn seconds before it appears.
@export var sweep_interval := 25.0
@export var sweep_warn := 2.0
@export var sweep_x_min := 12.0 # from the centre line; the five lanes end at about 10
@export var sweep_x_max := 80.0
@export var sweep_start_ahead := 190.0 # beyond the battle pockets, so they are caught as it comes


static func load_zone(zone: String) -> RouteDef:
	var path := "res://minigames/runner/routes/%s.tres" % zone
	if not zone.is_empty() and ResourceLoader.exists(path):
		var def := load(path) as RouteDef
		if def != null:
			return def
	push_warning("Unknown or missing runner zone '%s'; using supply_road." % zone)
	return load("res://minigames/runner/routes/supply_road.tres") as RouteDef
