class_name FilmFatigue extends RefCounted
## Filming the same thing twice pays less (the director, 2026-11-20). Each subject type
## (`type_name`) has a fatigue in this run. Filming a type tires it: after TIRED_AFTER seconds of
## filming one type it pays FACTOR_TIRED (about 40%), and never less than FLOOR. Fatigue recovers
## fully over RECOVER_SECONDS of not filming that type. A snap pays at the type's current factor
## and tires it too. Grazes are exempt (they never ask this class). Kills are a type like any other.
## All numbers are provisional and in one place, here.

const TIRED_AFTER := 8.0       # seconds of filming one type until it pays FACTOR_TIRED
const FACTOR_TIRED := 0.4
const FLOOR := 0.25            # a type never pays less than this
const RECOVER_SECONDS := 20.0  # a fully tired type, left alone, is fresh again after this long
const SNAP_SECONDS := 2.0      # a snap tires its type like this many seconds of filming
const SEEN_IT_BELOW := 0.6     # the reticle says SEEN IT under this factor

## Seconds of filming at which the floor is reached (10 s with the numbers above).
const MAX_SECONDS := TIRED_AFTER * (1.0 - FLOOR) / (1.0 - FACTOR_TIRED)

var _seconds := {}   # type -> tired seconds, 0 to MAX_SECONDS


## What a type pays now, as a fraction of full pay (1.0 fresh, FLOOR at worst).
func factor(type: String) -> float:
	var s: float = _seconds.get(type, 0.0)
	return maxf(FLOOR, 1.0 - (1.0 - FACTOR_TIRED) * s / TIRED_AFTER)


func seen_it(type: String) -> bool:
	return factor(type) < SEEN_IT_BELOW


## Call every physics step with the type being filmed ("" when nothing is): that type tires, every
## other one recovers.
func step(delta: float, filmed: String) -> void:
	for type in _seconds.keys():
		if type == filmed:
			continue
		var s: float = maxf(0.0, _seconds[type] - delta * MAX_SECONDS / RECOVER_SECONDS)
		if s <= 0.0:
			_seconds.erase(type)
		else:
			_seconds[type] = s
	if filmed != "":
		_seconds[filmed] = minf(MAX_SECONDS, float(_seconds.get(filmed, 0.0)) + delta)


func add_snap(type: String) -> void:
	_seconds[type] = minf(MAX_SECONDS, float(_seconds.get(type, 0.0)) + SNAP_SECONDS)


func tired_seconds(type: String) -> float:
	return _seconds.get(type, 0.0)
