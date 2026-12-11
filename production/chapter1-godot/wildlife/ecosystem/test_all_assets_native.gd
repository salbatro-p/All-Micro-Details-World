extends SceneTree
## Native asset coverage check; does not certify art quality, physics or real ecology.
const Encounters=preload("res://fauna_atlas/field_encounter.gd")
const Bounds=preload("res://fauna_atlas/creature_bounds.gd")
const Core=preload("res://wildlife/ecosystem/decision_kernel.gd")
const Roster=preload("res://wildlife/ecosystem/flight_roster.gd")
const Hero=preload("res://wildlife/ecosystem/hero_visual.gd")
var fail: Array[String]=[]
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var encounter:=Encounters.new()
	root.add_child(encounter)
	var core=Core.new()
	var rows: Array[Dictionary]=[]
	var playable_count:=0
	var playable_skinned:=0
	var playable_procedural:=0
	for id in encounter.atlas.species:
		var d: Dictionary=core.definitions[id]
		var visual:=encounter.build_visual(id)
		if visual==null:
			fail.append(id+": no scene")
			continue
		encounter.add_child(visual)
		if encounter.source=="procedural candidate" and visual.has_method("setup"):
			visual.setup(encounter.profiles[id],3)
		var box:=Bounds.measure(visual)
		var expected: String=d.asset_kind
		var row: Dictionary={"id":id,"source":encounter.source,"expected":expected,"bounds_m":[box.size.x,box.size.y,box.size.z],"mode":d.locomotion}
		if box.size.length()<=0.00001 or not box.size.is_finite():
			fail.append(id+": empty/non-finite bounds")
		if encounter.source!=expected.replace("_"," "):
			fail.append(id+": unexpected fallback")
		if encounter.source=="skinned candidate":
			var animator:=Hero.find_animator(visual)
			row["animations"]=animator.get_animation_list().size() if animator!=null else 0
			if animator==null or animator.get_animation_list().is_empty(): fail.append(id+": missing animation")
		row["playable"]=Roster.allows(id)
		if row["playable"]:
			playable_count+=1
			if encounter.source=="skinned candidate": playable_skinned+=1
			elif encounter.source=="procedural candidate": playable_procedural+=1
		rows.append(row)
		encounter.remove_child(visual)
		visual.queue_free()
		await process_frame
	if rows.size()!=291: fail.append("incomplete asset count")
	if playable_count!=Roster.PLAYABLE_COUNT: fail.append("incomplete playable count")
	var result={"coverage":rows.size(),"playable_count":playable_count,"playable_skinned":playable_skinned,"playable_procedural":playable_procedural,"failures":fail,"assets":rows,"scope":"native import/scene bounds only; no visual or ecological approval"}
	var f:=FileAccess.open("user://p05_catalog_asset_audit.json",FileAccess.WRITE)
	if f!=null: f.store_string(JSON.stringify(result,"  "))
	print("P05 CATALOG ASSET AUDIT ",rows.size(),"/291; playable=",playable_count," skinned=",playable_skinned," procedural=",playable_procedural,"; failures=",fail)
	quit(1 if not fail.is_empty() else 0)
