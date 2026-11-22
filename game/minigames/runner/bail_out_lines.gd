class_name BailOutLines extends RefCounted
## The lines that play over a run's finale, by set. ALL PLACEHOLDERS: the real sets are open
## (docs/game_design.md, FAILURE: NO RESTARTS); the director writes them.
## The three bailed_* sets use the director's example from the design doc, copied exactly.
##   bailed_cut_short  the shields went in the first half of the route
##   bailed_barely     the shields went in the second half
##   bailed_huge       the shields went and the score is high (see HUGE_FACTOR)
##   complete          the route timer ran out with shields left
##   early             the player turned back (the bail-out key)

## A burning finale plays bailed_huge when the run's followers are above this many times the
## route's typical run (RouteDef.typical_followers). Provisional.
const HUGE_FACTOR := 1.5

const DIRECTOR_EXAMPLE: Array[String] = [
	"MC: \"Alright! That's as much as she can take.\"",
	"Chip: \"No! Just a little more!\"",
	"MC: \"You ain't gonna take me along with your death wish, we're turning around!\"",
]

const SETS := {
	"bailed_cut_short": DIRECTOR_EXAMPLE,
	"bailed_barely": DIRECTOR_EXAMPLE,
	"bailed_huge": DIRECTOR_EXAMPLE,
	"complete": ["MC: \"End of the road. We're heading home.\" [placeholder]"],
	"early": ["MC: \"That's enough. We're turning back.\" [placeholder]"],
}


## Which set a finale plays. `progress` is how far along the route the shields went (0-1).
static func pick(outcome: String, progress: float, followers: float, typical: float) -> String:
	if outcome != "bailed":
		return outcome if SETS.has(outcome) else "complete"
	if typical > 0.0 and followers > HUGE_FACTOR * typical:
		return "bailed_huge"
	return "bailed_cut_short" if progress < 0.5 else "bailed_barely"


static func lines(set_name: String) -> Array:
	return SETS.get(set_name, [])
