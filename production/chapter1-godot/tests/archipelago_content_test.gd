extends SceneTree
const Regions=preload("res://frontier/island_regions.gd")
const Recovery=preload("res://frontier/island_recovery.gd")
const Land=preload("res://frontier/world_landforms.gd")
const State=preload("res://state.gd")
var errors:Array[String]=[]
func check(ok:bool,label:String)->void:
	if not ok:errors.append(label)
func _initialize()->void:
	check(Regions.PROFILES.size()==16,"region count")
	var state:=State.new()
	state.start(54321)
	var counts:Dictionary={}
	var first:Dictionary={}
	for id:int in range(16):
		var shape:Array=Land.SHAPES[id]
		var center:=Vector2(float(shape[0]),float(shape[1]))
		var radius:=Vector2(float(shape[2]),float(shape[3]))
		var lo:=Vector2i(((center-radius)/Recovery.CELL).floor())
		var hi:=Vector2i(((center+radius)/Recovery.CELL).ceil())
		for z:int in range(lo.y,hi.y+1):
			for x:int in range(lo.x,hi.x+1):
				var cell:=Vector2i(x,z)
				var row:=Recovery.candidate(54321,cell)
				if row.is_empty() or row.island!=id:continue
				check(row==Recovery.candidate(54321,cell),"deterministic")
				var at:Vector2=row.at
				var chunk:=Vector2i((at/Recovery.CHUNK).floor())
				check(Recovery.chunk_candidate(54321,chunk)==row,"chunk ownership")
				check(Land.height(int(at.x),int(at.y),54321,"overworld")>Land.SEA,"dry site")
				check(at.length()>=Regions.PROTECTED,"opening protection")
				counts[id]=int(counts.get(id,0))+1
				if first.is_empty() and not row.sealed:first=row
		check(int(counts.get(id,0))>0,"island without recovery site "+str(id))
	check(not first.is_empty(),"open cache exists")
	if not first.is_empty():
		var amount:=int(first.amount)
		var item:=str(first.item)
		check(not Recovery.claim(state,first).is_empty(),"claim")
		check(state.count(item)==amount,"reward")
		check(Recovery.claim(state,first).is_empty() and state.count(item)==amount,"no duplication")
		var restored:=State.new()
		check(restored.restore(JSON.parse_string(JSON.stringify(state.snapshot()))),"save round trip")
		check(Recovery.claim(restored,first).is_empty(),"persistent claim")
	print("ARCHIPELAGO_CONTENT counts=",counts," errors=",errors)
	quit(0 if errors.is_empty() else 1)
