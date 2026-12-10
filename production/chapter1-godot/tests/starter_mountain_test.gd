extends SceneTree
const Island=preload("res://frontier/starter_island.gd")
const State=preload("res://state.gd")
const SEA=preload("res://physics/ocean_motion.gd").SURFACE

func prior(x: int,z: int,seed_id: int) -> float:
	var phase:=float(posmod(seed_id,104729))*.011
	var land:=4.5+3.2*sin(float(x)*.044+phase)+3.1*cos(float(z)*.048-phase)
	land+=1.25*sin(float(x+z)*.081+phase)
	var original:=maxf(land-3.6,Island.starter(float(x),float(z)))
	var r:=Vector2(x,z).length()
	var blend:=smoothstep(64.0,100.0,r)*(1.0-smoothstep(240.0,280.0,r))
	return maxf(original,lerpf(original,Island.expanded_starter(float(x),float(z)),blend))

func _initialize()->void:
	var failures:Array[String]=[]
	for seed_id: int in [54321,100579,29764,8063,6262]:
		var state:=State.new()
		state.start(seed_id)
		var raised_wet:=0
		var interior_wet:=0
		var old_wet:=0
		var new_wet:=0
		var highland:=0
		var peak:=0.0
		var max_step:=0.0
		var lowered:=false
		var protected_changed:=false
		for z: int in range(-240,241):
			for x: int in range(-240,241):
				var radius:=Vector2(x,z).length()
				if radius>280.0:continue
				var before:=prior(x,z,seed_id)
				var after:=state.baseline(x,z,"overworld")
				if radius<=165.0 and after<before-.0001:lowered=true
				if radius<=64.0 and after!=before:protected_changed=true
				if radius>=64.0 and radius<=180.0:
					if before<=SEA:old_wet+=1
					if after<=SEA:new_wet+=1
					if before<=SEA and after>SEA:raised_wet+=1
					if after>=10.0:highland+=1
				if radius>=82.0 and radius<=170.0 and after<=SEA:interior_wet+=1
				if radius>64.0:
					peak=maxf(peak,after)
					max_step=maxf(max_step,maxf(absf(after-state.baseline(x+1,z,"overworld")),absf(after-state.baseline(x,z+1,"overworld"))))
		if lowered:failures.append("lowered terrain "+str(seed_id))
		if protected_changed:failures.append("protected core "+str(seed_id))
		if interior_wet!=0:failures.append("wet interior belt "+str(seed_id))
		if raised_wet<1500:failures.append("insufficient infill "+str(seed_id))
		if highland<10000 or peak<12.0 or peak>13.51:failures.append("ridge height or area "+str(seed_id))
		if max_step>1.35:failures.append("abrupt height step "+str(seed_id))
		print("MOUNTAIN_PASS ",JSON.stringify({"seed":seed_id,"old_wet_m2":old_wet,"new_wet_m2":new_wet,"infill_m2":raised_wet,"interior_wet_m2":interior_wet,"highland_m2":highland,"peak_m":peak,"max_axis_step_m":max_step}))
	print("MOUNTAIN_TEST failures=",failures)
	quit(0 if failures.is_empty() else 1)
