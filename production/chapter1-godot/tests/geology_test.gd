extends SceneTree
const State=preload("res://state.gd")
const Geo=preload("res://geology/strata.gd")
const Volume=preload("res://volume.gd")
var errors:Array[String]=[]
func check(ok:bool,label:String)->void:
	if not ok:errors.append(label)
func _initialize()->void:
	var state:=State.new()
	state.start(54321)
	var caves:=state.caves()
	check(caves.size()>=8,"at least eight natural cave candidates for seed 54321")
	for seed_id:int in [100579,29764,8063,6262]:
		check(Geo.cave_layout(seed_id,"overworld").size()>=8,"at least eight cave candidates "+str(seed_id))
	check(caves==Geo.cave_layout(54321,"overworld"),"deterministic caves")
	check(Geo.cave_layout(54321,"far_shore").is_empty(),"other world protected")
	for cave:Dictionary in caves:
		var center:=Vector3i(Vector3(cave.c).round())
		var surface:=state.height(center.x,center.z,state.occupied)
		check(surface-center.y>5.0,"chamber roof")
		check(state.volume_value(center,surface)<0.0,"actual chamber air")
		var id:=Vector2i(floori(center.x/16.0),floori(center.z/16.0))
		check(state.volume_chunks().has(id),"natural cave chunk activation")
		var bands:=Volume.slab_ranges(state,id*16,16)
		var covered:=false
		for band:Vector2i in bands:
			if center.y>=band.x and center.y<band.y:covered=true
		check(covered,"chamber slab")
		check(absf(Geo.column_surface(Vector2i(center.x,center.z),surface,{},caves)-surface)<.001,"intact roof remains visible")
	# Find mineralized stone deterministically, away from story and natural caves.
	var found:=Vector3i.ZERO
	var material:=""
	for z:int in range(-180,181,4):
		if not material.is_empty():break
		for x:int in range(-180,181,4):
			if not Geo.enabled(x,z,"overworld") or state.cave_column(Vector2i(x,z)):continue
			var h:=state.height(x,z,"overworld")
			if h<26.0:continue
			for depth:int in range(3,23):
				var at:=Vector3i(x,floori(h)-depth,z)
				var record:=state.geology_at(at)
				if not str(record.ore).is_empty():
					found=at
					material=record.ore
					break
			if not material.is_empty():break
	check(not material.is_empty(),"mineral vein exists")
	if not material.is_empty():
		state.world().buildings.axe=true
		state.world().buildings.bench=true
		state.world().buildings.hammer=true
		var n:=state.carve(found,false)
		check(n>0 and state.count(material)>0,"ore extracted into pack")
		var balance:=state.bag.duplicate()
		var same:=state.carve(found,false)
		check(same==0 and state.bag==balance,"no repeat rewards")
		var restored:=State.new()
		check(restored.restore(JSON.parse_string(JSON.stringify(state.snapshot()))),"ore receipt save roundtrip")
		check(restored.bag==balance,"raw stock preserved")
		check(state.carve(found,true)==n,"same material backfill")
		check(state.count(material)==0 and state.world().get("geology_receipts",{}).is_empty(),"ore cannot be duplicated by fill")
	print("GEOLOGY caves=",caves.size()," failures=",errors)
	quit(0 if errors.is_empty() else 1)
