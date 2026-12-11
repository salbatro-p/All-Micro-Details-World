extends RefCounted
## Per-world modular construction records: bounded integer 2 m cells and quarter-metre elevations.
const SurveyFooting = preload("res://expedition/survey_ledger.gd")
const WorksFooting = preload("res://settlement/works_ledger.gd")
const GAP := 2.0
const CAP := 384
const LIMIT := 8385
const PIECES := ["deck","wall","ramp","foundation","floor","panel","door","window","stairs","roof","column","fence","chest","tank","drive","pump","grow","processor","stone_floor","stone_panel","stone_column","stone_roof","stone_fence","ceramic_floor","ceramic_panel","ceramic_column","ceramic_roof","ceramic_fence"]
const NAME := {"deck":"Timber deck","wall":"Screen wall","ramp":"Timber ramp","foundation":"Foundation","floor":"Floor","panel":"Panel","door":"Door","window":"Window","stairs":"Stairs","roof":"Roof","column":"Column","fence":"Fence","chest":"Chest","tank":"Tank","drive":"Drive","pump":"Pump","grow":"Grow","processor":"Processor","stone_floor":"Stone floor","stone_panel":"Stone panel","stone_column":"Stone column","stone_roof":"Stone roof","stone_fence":"Stone fence","ceramic_floor":"Ceramic floor","ceramic_panel":"Ceramic panel","ceramic_column":"Ceramic column","ceramic_roof":"Ceramic roof","ceramic_fence":"Ceramic fence"}
const COST := {"deck":{"wood":2},"wall":{"wood":3,"fiber":1},"ramp":{"wood":3,"stone":1},"foundation":{"stone":4},"floor":{"wood":3},"panel":{"wood":3,"fiber":1},"door":{"wood":4,"fiber":1},"window":{"wood":3,"glass":1},"stairs":{"wood":5,"stone":1},"roof":{"wood":4},"column":{"wood":3},"fence":{"wood":2,"fiber":1},"chest":{"wood":4},"tank":{"ceramic":3,"wood":1},"drive":{"stone":4,"ceramic":2,"wood":2},"pump":{"ceramic":2,"wood":2},"grow":{"wood":3,"fiber":2},"processor":{"stone":5,"ceramic":3},"stone_floor":{"stone":5,"wood":1},"stone_panel":{"stone":5,"wood":1},"stone_column":{"stone":4,"wood":1},"stone_roof":{"stone":5,"wood":1},"stone_fence":{"stone":5,"wood":1},"ceramic_floor":{"ceramic":4,"stone":1},"ceramic_panel":{"ceramic":4,"stone":1},"ceramic_column":{"ceramic":3,"stone":1},"ceramic_roof":{"ceramic":4,"stone":1},"ceramic_fence":{"ceramic":4,"stone":1}}
const HEIGHT := {"deck":0.2,"wall":1.92,"ramp":0.92,"foundation":0.25,"floor":0.25,"panel":1.92,"door":2,"window":2,"stairs":1,"roof":0.25,"column":2,"fence":1.2,"chest":0.9,"tank":1.25,"drive":1.15,"pump":1.05,"grow":0.65,"processor":1.3,"stone_floor":0.25,"stone_panel":1.92,"stone_column":2,"stone_roof":0.25,"stone_fence":1.2,"ceramic_floor":0.25,"ceramic_panel":1.92,"ceramic_column":2,"ceramic_roof":0.25,"ceramic_fence":1.2}
const FAMILY := {"foundation":"foundation","floor":"floor","panel":"panel","door":"door","window":"window","stairs":"stairs","roof":"roof","column":"column","fence":"fence","chest":"chest","tank":"tank","drive":"drive","pump":"pump","grow":"grow","processor":"processor","stone_floor":"floor","stone_panel":"panel","stone_column":"column","stone_roof":"roof","stone_fence":"fence","ceramic_floor":"floor","ceramic_panel":"panel","ceramic_column":"column","ceramic_roof":"roof","ceramic_fence":"fence"}
const TIER := {"foundation":0,"floor":0,"panel":0,"door":0,"window":1,"stairs":0,"roof":0,"column":0,"fence":0,"chest":0,"tank":2,"drive":2,"pump":2,"grow":0,"processor":2,"stone_floor":0,"stone_panel":0,"stone_column":0,"stone_roof":0,"stone_fence":0,"ceramic_floor":2,"ceramic_panel":2,"ceramic_column":2,"ceramic_roof":2,"ceramic_fence":2}
const CATEGORIES=[["deck","wall","ramp","foundation","floor","roof"],["panel","door","window","stairs","column","fence"],["chest","tank","drive","pump","grow","processor"],["stone_floor","stone_panel","stone_column","stone_roof","stone_fence"],["ceramic_floor","ceramic_panel","ceramic_column","ceramic_roof","ceramic_fence"]]
const CATEGORY_NAMES=["Footings & floors","Walls & access","Industry & storage","Stone","Ceramic"]
static func category(kind:String)->int:
	for i:int in range(CATEGORIES.size()):
		if kind in CATEGORIES[i]:return i
	return 0
static func next_category(index:int)->int:
	return PIECES.find(CATEGORIES[(category(PIECES[index])+1)%CATEGORIES.size()][0])
const MAX_SUPPORT_DEPTH:=8
const WEAR_PERIOD:=600
const Net=preload("res://construction/p08_network.gd")

static func family(kind:String)->String:
	return str(FAMILY.get(kind,kind))

static func unlocked(state:RefCounted,kind:String)->bool:
	var level:=int(TIER.get(kind,0))
	return (level==0 or state.knowledge.get("optics_tested",false)) and (level<2 or state.world().buildings.has("kiln"))


static func key(x: int,z: int,y: int) -> String:
	return "%d:%d:%d" % [x,z,y]

static func entry(kind: String,x: int,z: int,y: int,rot: int,parent: String="") -> Dictionary:
	return {"kind":kind,"x":x,"z":z,"y":y,"rot":rot,"support":parent}

static func origin(e: Dictionary) -> Vector3:
	return Vector3(int(e.x)*GAP,int(e.y)*0.25,int(e.z)*GAP)

static func existing(state: RefCounted) -> Dictionary:
	return state.world().get("construction",{})

static func protected_site(state: RefCounted,at: Vector2) -> bool:
	return state.occupied!="overworld" or reserved(at)

static func reserved(at: Vector2) -> bool:
	return at.length()<7.7 or at.distance_to(Vector2(18,10))<5.4 or SurveyFooting.protected_foot(at,true) or WorksFooting.supports(at)

static func protected_ground(records: Dictionary,at: Vector2) -> bool:
	for r: Dictionary in records.values():
		var p:=Vector2(r.x,r.z)*GAP
		var local: Vector2=(at-p).rotated(float(r.rot)*PI/2.0)
		if absf(p.x-at.x)<1.20 and absf(p.y-at.y)<1.20 or (r.kind=="ramp" and absf(local.x)<1.1 and local.y>=0.0 and local.y<1.72):
			return true
	return false

static func natural(v: Variant,lo: int,hi: int) -> bool:
	if not (v is int or v is float):
		return false
	var x:=float(v)
	return is_finite(x) and x>=lo and x<=hi and x==floorf(x)

static func shape_valid(k: Variant,r: Variant) -> bool:
	if not k is String or not r is Dictionary or r.size()!=6:
		return false
	for name: String in ["kind","x","z","y","rot","support"]:
		if not r.has(name):
			return false
	return r.kind in PIECES and natural(r.x,-LIMIT,LIMIT) and natural(r.z,-LIMIT,LIMIT) and natural(r.y,1,2040) and natural(r.rot,0,3) and r.support is String and r.support.length()<32 and k==key(int(r.x),int(r.z),int(r.y))

static func overlap(a: Dictionary,b: Dictionary) -> bool:
	if int(a.x)!=int(b.x) or int(a.z)!=int(b.z):
		return false
	var ay := float(a.y)*0.25
	var by := float(b.y)*0.25
	return ay+float(HEIGHT[a.kind])-0.025>by and by+float(HEIGHT[b.kind])-0.025>ay

static func support_for(rec: Dictionary,r: Dictionary) -> String:
	var kind:=family(str(r.kind))
	for id:String in rec:
		var base:Dictionary=rec[id]
		var f:=family(str(base.kind))
		var distance:=absi(int(r.x)-int(base.x))+absi(int(r.z)-int(base.z))
		var rise:=int(r.y)-int(base.y)
		# Preserve the old one-cell deck cantilever and legacy wall support.
		if r.kind=="deck" and str(base.support).is_empty():
			if base.kind=="deck" and distance==1 and rise==0:return id
			if base.kind=="wall" and distance==0 and rise==8:return id
		# The upper landing belongs to the cell beyond the high end, not above the treads.
		if f=="stairs" and rise==4 and kind in ["floor","deck"]:
			var direction:=Vector3i((Basis(Vector3.UP,float(base.rot)*PI/2.0)*Vector3.FORWARD).round())
			if int(r.x)-int(base.x)==direction.x and int(r.z)-int(base.z)==direction.z:return id
		# All new supports are strictly below their load: no circular chains.
		if distance!=0 or rise<=0:continue
		if f in ["foundation","floor","deck","roof"] and rise==1 and kind not in ["foundation","roof"]:return id
		if f in ["column","panel","wall","door","window"] and rise==8 and kind in ["floor","roof","deck","column"]:return id
	return ""

# Bounded game-unit support tree. A support cannot carry an unlimited chain.
static func weight(kind:String)->int:
	if kind.begins_with("stone_") or kind.begins_with("ceramic_") or kind=="foundation":return 3
	return 2 if Net.is_station(kind) else 1
static func capacity(kind:String)->int:
	var f:=family(kind)
	if f=="foundation":return 32
	if f=="column":return 20 if kind.begins_with("stone_") or kind.begins_with("ceramic_") else 12
	if f in ["wall","panel","door","window"]:return 8
	if f in ["floor","roof","deck"]:return 10
	if f=="stairs":return 5
	return 0
static func ancestors(rec:Dictionary,id:String)->Array[String]:
	var result:Array[String]=[]
	while not id.is_empty() and rec.has(id) and id not in result:
		result.append(id)
		id=str(rec[id].support)
	return result
static func stability(rec:Dictionary,r:Dictionary)->bool:
	var parent:=str(r.support)
	if parent.is_empty():return true
	var chain:=ancestors(rec,parent)
	if chain.is_empty() or chain.size()>MAX_SUPPORT_DEPTH:return false
	var load:=weight(str(r.kind))
	for id:String in chain:
		var used:=0
		for other:String in rec:
			if other!=id and id in ancestors(rec,str(rec[other].support)):used+=weight(str(rec[other].kind))
		if used+load>capacity(str(rec[id].kind)):return false
	return true

static func condition(state:RefCounted,id:String)->int:
	return int(state.world().get("p08_condition",{}).get(id,100))
static func wear(w:Dictionary,from_tick:int,to_tick:int)->void:
	var periods:=floori(float(to_tick)/WEAR_PERIOD)-floori(float(from_tick)/WEAR_PERIOD)
	if periods<=0:return
	var records:Dictionary=w.get("construction",{})
	var condition_map:Dictionary=w.get("p08_condition",{})
	for id:String in records:
		var kind:=str(records[id].kind)
		if not FAMILY.has(kind):continue
		var loss:=periods*(1 if kind.begins_with("stone_") or kind.begins_with("ceramic_") or kind=="foundation" else 2)
		condition_map[id]=maxi(1,int(condition_map.get(id,100))-loss)
	if not condition_map.is_empty():w["p08_condition"]=condition_map
static func condition_valid(raw:Variant,rec:Dictionary)->bool:
	if not raw is Dictionary or raw.size()>CAP:return false
	for id in raw:
		if not rec.has(id) or not FAMILY.has(rec[id].kind) or not natural(raw[id],1,99):return false
	return true
static func repair(state:RefCounted,id:String)->bool:
	var records:=existing(state)
	if not records.has(id) or condition(state,id)>=100:return false
	var kind:String=records[id].kind
	var bill:Dictionary={}
	for item:String in COST[kind]:
		bill[item]=maxi(1,ceili(float(COST[kind][item])*.25))
	if not state.spend(bill):return false
	state.world().p08_condition.erase(id)
	return true

static func valid(raw: Variant) -> bool:
	if not raw is Dictionary or raw.size()>CAP:
		return false
	for k in raw:
		if not shape_valid(k,raw[k]):
			return false
	var by_cell := {}
	for k in raw:
		var r: Dictionary=raw[k]
		var cell := Vector2i(int(r.x),int(r.z))
		var o:=origin(r)
		for dx in [-0.88,0.88]:
			for dz in [-0.88,0.88]:
				if reserved(Vector2(o.x+dx,o.z+dz)):
					return false
		var prior: Array=by_cell.get(cell,[])
		for other: Dictionary in prior:
			if overlap(r,other):
				return false
		prior.append(r)
		by_cell[cell]=prior
		if r.support!="":
			if not raw.has(r.support) or support_for({r.support:raw[r.support]},r)!=r.support:
				return false
	return true

static func can_pay(state: RefCounted,kind: String) -> bool:
	if kind not in PIECES:
		return false
	for k in COST[kind]:
		if state.count(k)<COST[kind][k]:
			return false
	return true

static func attach_record(state: RefCounted,r: Dictionary) -> bool:
	if state.occupied!="overworld" or not state.world().buildings.has("bench") or r.kind not in PIECES or not unlocked(state,r.kind):
		return false
	var id:=key(int(r.x),int(r.z),int(r.y))
	var old:=existing(state)
	if not shape_valid(id,r) or old.has(id) or old.size()>=CAP or not can_pay(state,r.kind) or not Net.can_install(state,r.kind):
		return false
	var o:=origin(r)
	for dx in [-0.88,0.88]:
		for dz in [-0.88,0.88]:
			if protected_site(state,Vector2(o.x+dx,o.z+dz)):
				return false
	if r.support!="" and (not old.has(r.support) or support_for({r.support:old[r.support]},r)!=r.support):
		return false
	for other: Dictionary in old.values():
		if overlap(r,other):
			return false
	if not stability(old,r):return false
	if not state.spend(COST[r.kind]):
		return false
	if not state.world().has("construction"):
		state.world().construction={}
	state.world().construction[id]=r.duplicate()
	Net.install(state,id,str(r.kind))
	return true

static func removable(rec: Dictionary,id: String) -> bool:
	if not rec.has(id):
		return false
	for other: Dictionary in rec.values():
		if other.support==id:
			return false
	return true

static func recycle(state: RefCounted,id: String) -> bool:
	var rec:=existing(state)
	if state.occupied!="overworld" or not removable(rec,id) or not Net.can_remove(state,id):
		return false
	var kind:String=str(rec[id].kind)
	Net.remove(state,id)
	state.world().get("p08_condition",{}).erase(id)
	rec.erase(id)
	if kind in ["deck","wall","ramp"]:state.add("wood",1)
	else:
		for item:String in COST[kind]:
			var amount:=floori(float(COST[kind][item])*.5)
			if amount>0:state.add(item,amount)
	return true
