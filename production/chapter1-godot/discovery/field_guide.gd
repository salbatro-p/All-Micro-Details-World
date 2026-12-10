extends RefCounted
## Game-only acquisition guidance. Never grants items, creates resources or promises reachability.
const RAW=preload("res://geology/strata.gd").RAW
const Garden=preload("res://campaign/camp_garden.gd")
const FALLBACK="res://presentation/icons/ui_book.svg"

const PORTRAITS={
	"copper_ore":preload("res://presentation/discovery_art/copper_ore.svg"),
	"iron_ore":preload("res://presentation/discovery_art/iron_ore.svg"),
	"tin_ore":preload("res://presentation/discovery_art/tin_ore.svg"),
	"bauxite":preload("res://presentation/discovery_art/bauxite.svg"),
	"coal":preload("res://presentation/discovery_art/coal.svg"),
	"sulfur":preload("res://presentation/discovery_art/sulfur.svg"),
	"limestone":preload("res://presentation/discovery_art/limestone.svg"),
	"clay":preload("res://presentation/discovery_art/clay.svg"),
	"quartz":preload("res://presentation/discovery_art/quartz.svg"),
	"stone":preload("res://presentation/discovery_art/stone.svg"),
	"wheat_produce":preload("res://presentation/discovery_art/wheat_produce.svg"),
	"flax_produce":preload("res://presentation/discovery_art/flax_produce.svg"),
	"nettle_produce":preload("res://presentation/discovery_art/nettle_produce.svg"),
	"garlic_produce":preload("res://presentation/discovery_art/garlic_produce.svg"),
	"sage_produce":preload("res://presentation/discovery_art/sage_produce.svg"),
	"willow_produce":preload("res://presentation/discovery_art/willow_produce.svg"),
	"cork_oak_produce":preload("res://presentation/discovery_art/cork_oak_produce.svg"),
	"barley_produce":preload("res://presentation/discovery_art/barley_produce.svg"),
	"lentil_produce":preload("res://presentation/discovery_art/lentil_produce.svg"),
	"potato_produce":preload("res://presentation/discovery_art/potato_produce.svg"),
	"thyme_produce":preload("res://presentation/discovery_art/thyme_produce.svg"),
	"peppermint_produce":preload("res://presentation/discovery_art/peppermint_produce.svg"),
	"rosemary_produce":preload("res://presentation/discovery_art/rosemary_produce.svg"),
	"lavender_produce":preload("res://presentation/discovery_art/lavender_produce.svg"),
	"bamboo_produce":preload("res://presentation/discovery_art/bamboo_produce.svg"),
	"reed_produce":preload("res://presentation/discovery_art/reed_produce.svg"),
	"cotton_produce":preload("res://presentation/discovery_art/cotton_produce.svg")
}

static func texture(entry:Dictionary)->Texture2D:
	var link:Dictionary=entry.get("link",{})
	var id:String=str(link.get("id",""))
	if str(entry.status) in ["runtime_link","related_runtime"] and PORTRAITS.has(id):return PORTRAITS[id]
	var path:String=str(entry.get("guide",{}).get("image",FALLBACK))
	if not ResourceLoader.exists(path,"Texture2D"):path=FALLBACK
	return load(path) as Texture2D

static func visual_label(entry:Dictionary)->String:
	var id:String=str(entry.get("link",{}).get("id",""))
	if PORTRAITS.has(id):
		if str(entry.status)=="runtime_link":return "Original stylized specimen portrait"
		if str(entry.status)=="related_runtime":return "Related specimen portrait · exact entry pending"
	match str(entry.get("guide",{}).get("visual","category")):
		"item_asset":return "Existing game item artwork"
		"related_asset":return "Related game item artwork (not the exact entry)"
	return "Category symbol · individual artwork pending"

static func nearest_starter(state:RefCounted,starter:Array,here:Vector3,item:String)->Dictionary:
	if state.occupied!="overworld":return {}
	var best:Dictionary={}
	var distance:=INF
	for i:int in range(starter.size()):
		var site:Array=starter[i]
		# Site 14 is conditional on the lookout quest; never advertise it here.
		if i==14 or str(site[2])!=item:continue
		if state.tick<int(state.world().removed.get("starter-%d"%i,-1)):continue
		var at:=Vector2(float(site[0]),float(site[1]))
		var d:=at.distance_to(Vector2(here.x,here.z))
		if d<distance:
			distance=d
			best={"at":at,"distance":d}
	return best

static func describe(entry:Dictionary,state:RefCounted,starter:Array,here:Vector3)->String:
	var g:Dictionary=entry.get("guide",{})
	var link:Dictionary=entry.get("link",{})
	var id:String=str(link.get("id",""))
	var mode:String=str(g.get("mode","pending"))
	var copy:=""
	match mode:
		"nursery":
			copy="Camp botanical nursery • X %.1f / Z %.1f. Build camp, select the crop and a free bed, then harvest when mature. The game uses nursery propagation stock (fiber + water)."%[Garden.SITE.x,Garden.SITE.y]
			var plant:Dictionary=state.flora.catalog.definitions.get(id.trim_suffix("_produce"),{})
			if str(plant.get("category","")) in ["forest","orchard"]:copy+=" Workbench also required."
			if state.occupied!="overworld":copy+=" Return to the overworld to use the nursery."
		"craft":
			copy="Field Kit → Craft / Blueprints. "+state.craft_status(id)
			if state.craft_status(id).is_empty():copy+="Blueprint ready."
		"processing":
			copy="Existing crafting / industry progression. Inspect the linked item in Field Kit; exact source process is not implemented."
		"gather","quartz":
			var site:=nearest_starter(state,starter,here,id)
			if not site.is_empty():
				var at:Vector2=site.at
				copy="Starter resource candidate • X %.0f / Z %.0f • %.0f m from you. Approach and use the normal interact / gather prompt. Reachability must be checked in the world."%[at.x,at.y,float(site.distance)]
			else:copy="No currently available unconditional starter site found in this world."
			if mode=="quartz":copy+=" Quartz can also occur in geological deposits."
		"deposit":
			copy="Overworld mineral deposits outside the protected opening. Build the existing axe and hammer to excavate mineralized samples. Use Find nearby deposit for a seed-derived candidate; exact access is not guaranteed."
		_:
			copy="Not yet obtainable as this entry. No confirmed spawn, acquisition route or individual artwork."
			var zones: Array=g.get("planned_zones",[])
			if not zones.is_empty():copy+="\nProposed game habitat (from source context, not a live spawn): "+", ".join(PackedStringArray(zones))+"."
			elif str(entry.kind).contains("اختراع"):copy+="\nPlanned research / crafting stage; no active recipe."
	if str(entry.status)=="related_runtime":copy+="\nOnly the related game item is obtainable; the exact entry is pending."
	return copy

static func can_scan(entry:Dictionary,state:RefCounted)->bool:
	var id:String=str(entry.get("link",{}).get("id",""))
	return state.occupied=="overworld" and id in RAW

static func nearby_deposit(entry:Dictionary,state:RefCounted,here:Vector3)->Dictionary:
	if not can_scan(entry,state):return {}
	var id:String=str(entry.link.id)
	var center:=Vector2i(roundi(here.x),roundi(here.z))
	var best:Dictionary={}
	var distance:=INF
	# Bounded, opt-in search; sampling, not exhaustive ore mapping.
	for dz:int in range(-64,65,8):
		for dx:int in range(-64,65,8):
			var at:=center+Vector2i(dx,dz)
			if Vector2(at).length()<=82.0 or state.terrain_build_protected(Vector2(at)):continue
			var surface:float=state.height(at.x,at.y,state.occupied)
			if surface<3.0:continue
			for depth:int in [3,6,10,15,20]:
				var p:=Vector3i(at.x,floori(surface)-depth,at.y)
				if p.y<2 or p.y>508:continue
				if state.volume_value(p,surface)<=0.0:continue
				var mineral:Dictionary=state.geology_at(p)
				if str(mineral.ore)!=id:continue
				var d:=Vector3(p).distance_to(here)
				if d<distance:
					distance=d
					best={"position":p,"depth":surface-p.y,"distance":d}
	return best
