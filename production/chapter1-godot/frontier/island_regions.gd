extends RefCounted
## Island-specific gameplay art direction, not verified climates or species ranges.
const Land=preload("res://frontier/world_landforms.gd")
const PROTECTED:=220.0
# name, habitat, tree density, evergreen ratio, dark/light foliage, cache resources
const PROFILES=[["Anfa Coast","woodland",1,0.42,"#386839","#91ad49","wood","fiber"],["Windgrass","grassland",0.32,0.1,"#657f42","#b8bc66","fiber","berries"],["Amber Woodland","woodland",1,0.18,"#727337","#b2a957","wood","berries"],["Needle Heights","mountain",0.8,0.9,"#284b40","#72956c","stone","quartz"],["Rainwood","rainforest",1.35,0.12,"#225e3c","#6da658","wood","fiber"],["Ochre Basin","savanna",0.3,0.06,"#827a3b","#b7a458","fiber","stone"],["Mist Ridge","mountain",0.68,0.88,"#375a53","#8ba597","stone","quartz"],["Salt Meadow","coast",0.2,0.04,"#6d8551","#b6ba79","fiber","berries"],["Copper Scrub","desert",0.13,0.05,"#807449","#c0ad75","stone","quartz"],["Fern Wilds","rainforest",1.25,0.13,"#266044","#72a55a","fiber","berries"],["Stormwood","woodland",0.92,0.67,"#325c48","#84a076","wood","stone"],["Shelter Isle","woodland",0.85,0.2,"#476d3c","#9eaf62","berries","wood"],["Highland Reach","mountain",0.65,0.95,"#345950","#9aa88b","quartz","stone"],["Verdant Frontier","rainforest",1.4,0.15,"#215b38","#6b9d4d","wood","berries"],["Dry Steppe","grassland",0.23,0.09,"#7b8042","#c1b66b","fiber","stone"],["Wild Crown","woodland",1.05,0.53,"#375b3c","#8fa967","wood","quartz"]]
static func island_at(x:float,z:float,seed_id:int)->int:
	var best:=-1
	var h:=Land.SEA
	for id:int in range(Land.SHAPES.size()):
		var candidate:=Land.island_height(x,z,seed_id,id)
		if candidate>h:
			best=id
			h=candidate
	return best

static func profile(x:float,z:float,seed_id:int,world:String)->Array:
	if world!="overworld" or Vector2(x,z).length()<PROTECTED:return []
	var id:=island_at(x,z,seed_id)
	return PROFILES[id] if id>=0 else []

static func habitat(x:float,z:float,height:float,seed_id:int,wet:bool)->Array[String]:
	if wet:return ["coast","ocean"]
	if height<2.0:return ["coast","grassland"]
	if height>110.0:return ["mountain"]
	var p:=profile(x,z,seed_id,"overworld")
	if p.is_empty():return ["woodland","grassland"]
	return [str(p[1])]

static func roll(seed_id:int,x:int,z:int,salt:int)->float:
	var n:int=(seed_id*69069+x*374761393+z*668265263+salt*7919)&0x7fffffff
	n=((n^(n>>13))*1274126177)&0x7fffffff
	return float(n^(n>>16))/2147483647.0
