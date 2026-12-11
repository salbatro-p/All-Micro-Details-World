extends SceneTree
const D=preload("res://wildlife/ecosystem/world_deployment.gd")
const A=preload("res://fauna_atlas/atlas.gd")
const C=preload("res://wildlife/ecosystem/decision_kernel.gd")
const R=preload("res://wildlife/ecosystem/flight_roster.gd")
var errors:Array[String]=[]
func check(ok:bool,label:String)->void:
	if not ok:errors.append(label)
func _initialize()->void:
	var d:=D.new()
	var a:=A.new()
	var c:=C.new()
	var expected:=0
	for id:String in a.species:
		if not R.allows(id) or not a.species[id].art.has("hero_asset"):continue
		expected+=1
		check(d.entries.has(id),"missing deployment "+id)
		if not d.entries.has(id):continue
		var row:Dictionary=d.entries[id]
		check(c.definitions.has(id),"definition "+id)
		check(ResourceLoader.exists(str(row.asset),"PackedScene"),"import "+id)
		check(not row.islands.is_empty(),"island assignment "+id)
		check(row.enabled,"enabled "+id)
		if row.paleo:
			for island in row.islands:check(island in D.PALEO_ISLANDS,"paleo isolation "+id)
	check(expected==256 and d.entries.size()==256,"exact owner roster")
	for island:int in range(16):
		var count:=0
		for row:Dictionary in d.entries.values():
			if island in row.islands:count+=1
		check(count>0,"island coverage "+str(island))
	print("WORLD_DEPLOYMENT expected=",expected," entries=",d.entries.size()," failures=",errors)
	quit(0 if not errors.is_empty() else 1)
