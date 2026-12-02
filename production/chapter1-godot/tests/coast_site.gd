extends RefCounted
## Deterministic coastal QA site on the real 54321 archipelago.
const BASIN := Vector3i(-60,0,-7)
const CUT := Vector3i(-60,0,-10)
const WET_POINT := Vector3(-59.5,-0.42,-7.5)

static func dig_basin(game: Node3D) -> int:
	game.state.world().buildings.axe = true
	var n: int = game.state.carve(BASIN,false)
	game.render_edits(BASIN.x,BASIN.z)
	return n

static func channel(game: Node3D,seal: bool) -> int:
	var total: int = game.state.carve(CUT,seal)
	game.render_edits(CUT.x,CUT.z)
	return total
