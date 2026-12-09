extends SceneTree
const Island=preload("res://frontier/starter_island.gd")
const State=preload("res://state.gd")
const SEA=preload("res://physics/ocean_motion.gd").SURFACE

func legacy(x: int,z: int,seed_id: int,which: String) -> float:
	var phase:=float(posmod(seed_id,104729))*.011
	if which!="overworld": phase+=2.7
	var land:=4.5+3.2*sin(float(x)*.044+phase)+3.1*cos(float(z)*.048-phase)
	land+=1.25*sin(float(x+z)*.081+phase)
	return maxf(land-3.6,Island.starter(float(x),float(z)))

func _initialize() -> void:
	var failures: Array[String]=[]
	var old_area:=0
	var target_area:=0
	for z: int in range(-240,241):
		for x: int in range(-240,241):
			if Island.starter(float(x),float(z))>SEA: old_area+=1
			if Island.expanded_starter(float(x),float(z))>SEA: target_area+=1
	var ratio:=float(target_area)/float(old_area)
	if absf(ratio-30.0)>.15: failures.append("starter template area")
	for seed_id: int in [54321,100579,29764,8063,6262]:
		var s:=State.new()
		s.start(seed_id)
		var old_land:=0
		var new_land:=0
		var new_core_land:=0
		for z: int in range(-240,241):
			for x: int in range(-240,241):
				var original:=legacy(x,z,seed_id,"overworld")
				var actual:=s.baseline(x,z,"overworld")
				if actual<original-.00001: failures.append("terrain lowered"); break
				if Vector2(x,z).length()<=Island.CORE_RADIUS and actual!=original: failures.append("protected core"); break
				if original>SEA: old_land+=1
				if actual>SEA:
					new_land+=1
					if Island.expanded_starter(float(x),float(z))>SEA: new_core_land+=1
		if new_land-old_land<35000: failures.append("insufficient added dry land "+str(seed_id))
		if float(new_core_land)/float(target_area)<.90: failures.append("expanded footprint coverage "+str(seed_id))
		for p: Vector2i in [Vector2i(400,0),Vector2i(-300,300),Vector2i(0,280),Vector2i(90,90)]:
			if s.baseline(p.x,p.y,"far_shore")!=legacy(p.x,p.y,seed_id,"far_shore"): failures.append("other world changed")
			if Vector2(p).length()>=Island.OUTER_LIMIT and s.baseline(p.x,p.y,"overworld")!=legacy(p.x,p.y,seed_id,"overworld"): failures.append("outer archipelago changed")
		print("STARTER_ISLAND ",JSON.stringify({"seed":seed_id,"legacy_sample_land_m2":old_land,"expanded_sample_land_m2":new_land,"added_land_m2":new_land-old_land,"dry_inside_target_m2":new_core_land}))
	print("STARTER_TEMPLATE ",JSON.stringify({"legacy_m2":old_area,"target_m2":target_area,"ratio":ratio,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
