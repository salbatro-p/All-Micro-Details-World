extends RefCounted
## Integer game units, typed ports, local networks. Every production recipe
## consumes real inventory; output capacity checked before any debit.
const PERIOD:=10
const CAP:=64
const STOCK:=100
const ITEMS=["wood","stone","fiber","quartz","berries","water","glass","ceramic","clay","power"]
const RECIPES={
	"chest":{"in":{},"out":{}},
	"tank":{"in":{"water":1},"out":{"water":1}},
	"drive":{"in":{"wood":1},"out":{"power":3}},
	"pump":{"in":{"water":1,"power":1},"out":{"water":1}},
	"grow":{"in":{"berries":1,"water":1},"out":{"berries":2}},
	"processor":{"in":{"clay":1,"power":2},"out":{"ceramic":1}}
}
static func is_station(kind:String)->bool:return RECIPES.has(kind)
static func read(state:RefCounted)->Dictionary:return state.world().get("p08",{})
static func record(state:RefCounted)->Dictionary:
	if not state.world().has("p08"):state.world().p08={"cursor":state.tick,"stations":{},"links":[],"doors":{}}
	return state.world().p08
static func install(state:RefCounted,id:String,kind:String)->void:
	if is_station(kind):record(state).stations[id]={"kind":kind,"input":{},"output":{},"wear":0,"cycles":0,"enabled":true}
static func can_install(state:RefCounted,kind:String)->bool:
	return not is_station(kind) or read(state).get("stations",{}).size()<CAP
static func can_remove(state:RefCounted,id:String)->bool:
	var r:=read(state)
	var s:Dictionary=r.get("stations",{}).get(id,{})
	if not s.is_empty() and (not s.input.is_empty() or not s.output.is_empty()):return false
	for e:Array in r.get("links",[]):
		if id in [e[0],e[1]]:return false
	return true
static func remove(state:RefCounted,id:String)->void:
	var r:=read(state)
	if r.is_empty():return
	r.stations.erase(id)
	r.doors.erase(id)
static func stock_add(bin:Dictionary,item:String,n:int)->void:
	var count:=int(bin.get(item,0))+n
	if count<=0:bin.erase(item)
	else:bin[item]=count
static func accepts(kind:String,item:String)->bool:
	return item in ITEMS and (kind=="chest" or RECIPES[kind]["in"].has(item))
static func outputs(kind:String,item:String)->bool:
	return item in ITEMS and (kind=="chest" or RECIPES[kind].out.has(item))
static func deposit(state:RefCounted,id:String,item:String,n:int)->bool:
	var s:Dictionary=read(state).get("stations",{}).get(id,{})
	if s.is_empty() or item=="power" or not accepts(s.kind,item) or n<=0 or int(s.input.get(item,0))+n>STOCK or state.count(item)<n:return false
	if not state.spend({item:n}):return false
	stock_add(s.input,item,n)
	return true
static func withdraw(state:RefCounted,id:String,item:String,n:int)->bool:
	var s:Dictionary=read(state).get("stations",{}).get(id,{})
	if s.is_empty() or item=="power" or item not in ITEMS or n<=0 or state.count(item)+n>1000000:return false
	var bin:Dictionary=s.output if int(s.output.get(item,0))>=n else s.input
	if int(bin.get(item,0))<n:return false
	stock_add(bin,item,-n)
	state.add(item,n)
	return true
static func discharge(state:RefCounted,id:String)->bool:
	# Energy is not a bag item. Explicitly dissipate stored energy before removal.
	var s:Dictionary=read(state).get("stations",{}).get(id,{})
	if s.is_empty():return false
	var removed:bool=s.input.erase("power")
	return s.output.erase("power") or removed
static func service(state:RefCounted,id:String)->bool:
	var s:Dictionary=read(state).get("stations",{}).get(id,{})
	if s.is_empty() or int(s.wear)<=0 or not state.spend({"stone":1}):return false
	s.wear=0
	return true
static func distance_ok(build:Dictionary,a:String,b:String)->bool:
	if not build.has(a) or not build.has(b):return false
	var p:Dictionary=build[a]
	var q:Dictionary=build[b]
	return Vector3((float(p.x)-float(q.x))*2.0,(float(p.y)-float(q.y))*.25,(float(p.z)-float(q.z))*2.0).length()<=8.0
static func link_valid(r:Dictionary,build:Dictionary,a:String,b:String,item:String)->bool:
	return a!=b and r.stations.has(a) and r.stations.has(b) and distance_ok(build,a,b) and outputs(r.stations[a].kind,item) and accepts(r.stations[b].kind,item)
static func link(state:RefCounted,a:String,b:String,item:String)->bool:
	var r:=read(state)
	if r.is_empty() or not link_valid(r,state.world().get("construction",{}),a,b,item):return false
	var edge:=[a,b,item]
	if edge in r.links:
		r.links.erase(edge)
		r.get("flow",{}).erase(str(edge))
		return true
	if r.links.size()>=128 or not state.spend({"fiber":1}):return false
	r.links.append(edge)
	return true
static func ready(s:Dictionary)->bool:
	if not s.enabled or int(s.wear)>=100:return false
	if s.kind=="chest":return not s.input.is_empty()
	var recipe:Dictionary=RECIPES[s.kind]
	for item:String in recipe["in"]:
		if int(s.input.get(item,0))<int(recipe["in"][item]):return false
	for item:String in recipe.out:
		if int(s.output.get(item,0))+int(recipe.out[item])>STOCK:return false
	return true
static func cycle(s:Dictionary)->void:
	if not ready(s):return
	if s.kind=="chest":
		for item:String in s.input.keys():
			var n:=mini(int(s.input[item]),STOCK-int(s.output.get(item,0)))
			if n>0:
				stock_add(s.input,item,-n)
				stock_add(s.output,item,n)
		return
	var recipe:Dictionary=RECIPES[s.kind]
	for item:String in recipe["in"]:
		if int(s.input.get(item,0))<int(recipe["in"][item]):return
	for item:String in recipe.out:
		if int(s.output.get(item,0))+int(recipe.out[item])>STOCK:return
	for item:String in recipe["in"]:stock_add(s.input,item,-int(recipe["in"][item]))
	for item:String in recipe.out:stock_add(s.output,item,int(recipe.out[item]))
	s.cycles=mini(1000000000,int(s.cycles)+1)
	if s.kind not in ["grow","tank"]:s.wear=int(s.wear)+1
static func advance(r:Dictionary,to_tick:int)->void:
	var cursor:=int(r.cursor)
	if to_tick<=cursor:return
	var periods:=floori(float(to_tick)/PERIOD)-floori(float(cursor)/PERIOD)
	var ids:Array=r.stations.keys()
	ids.sort()
	for _period:int in range(periods):
		r["flow"]={}
		# Transfer only existing outputs, then produce. No same-tick multi-hop amplification.
		for e:Array in r.links:
			var source:Dictionary=r.stations[e[0]]
			var target:Dictionary=r.stations[e[1]]
			var item:String=e[2]
			var n:=mini(2,mini(int(source.output.get(item,0)),STOCK-int(target.input.get(item,0))))
			if n>0:
				stock_add(source.output,item,-n)
				stock_add(target.input,item,n)
				r.flow[str(e)]=n
		for id:String in ids:cycle(r.stations[id])
	r.cursor=to_tick
static func natural(v:Variant,cap:int)->bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and v>=0 and v<=cap
static func valid(r:Variant,build:Dictionary,tick:int)->bool:
	if not r is Dictionary or r.size() not in [4,5] or not natural(r.get("cursor"),1000000000) or int(r.cursor)!=tick:return false
	if not r.get("stations") is Dictionary or not r.get("links") is Array or not r.get("doors") is Dictionary:return false
	if r.stations.size()>CAP or r.links.size()>128 or r.doors.size()>384:return false
	for id in r.stations:
		var s:Variant=r.stations[id]
		if not id is String or not build.has(id) or not s is Dictionary or s.size()!=6 or not RECIPES.has(s.get("kind")) or build[id].kind!=s.kind:return false
		if not s.get("enabled") is bool or not natural(s.get("wear"),100) or not natural(s.get("cycles"),1000000000):return false
		for field:String in ["input","output"]:
			var bin:Variant=s.get(field)
			if not bin is Dictionary:return false
			for item in bin:
				if not item is String or not natural(bin[item],STOCK) or int(bin[item])==0:return false
				if not (accepts(s.kind,item) if field=="input" else outputs(s.kind,item)):return false
	for id in build:
		if is_station(str(build[id].kind)) and not r.stations.has(id):return false
	var seen:Dictionary={}
	for e:Variant in r.links:
		if not e is Array or e.size()!=3 or not e[0] is String or not e[1] is String or not e[2] is String:return false
		if not link_valid(r,build,e[0],e[1],e[2]) or seen.has(str(e)):return false
		seen[str(e)]=true
	var flow:Variant=r.get("flow",{})
	if not flow is Dictionary:return false
	for key in flow:
		if not seen.has(key) or not natural(flow[key],2) or int(flow[key])==0:return false
	for id in r.doors:
		if not build.has(id) or build[id].kind!="door" or not r.doors[id] is bool:return false
	return true
