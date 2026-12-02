extends RefCounted
## Per-world modular construction records: bounded integer 2 m cells and quarter-metre elevations.
const SurveyFooting = preload("res://expedition/survey_ledger.gd")
const WorksFooting = preload("res://settlement/works_ledger.gd")
const GAP := 2.0
const CAP := 112
const LIMIT := 4000
const PIECES := ["deck","wall","ramp"]
const NAME := {"deck":"Timber deck","wall":"Screen wall","ramp":"Timber ramp"}
const COST := {"deck":{"wood":2},"wall":{"wood":3,"fiber":1},"ramp":{"wood":3,"stone":1}}
const HEIGHT := {"deck":0.20,"wall":1.92,"ramp":0.92}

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
	return r.kind in PIECES and natural(r.x,-LIMIT,LIMIT) and natural(r.z,-LIMIT,LIMIT) and natural(r.y,1,76) and natural(r.rot,0,3) and r.support is String and r.support.length()<32 and k==key(int(r.x),int(r.z),int(r.y))

static func overlap(a: Dictionary,b: Dictionary) -> bool:
	if int(a.x)!=int(b.x) or int(a.z)!=int(b.z):
		return false
	var ay := float(a.y)*0.25
	var by := float(b.y)*0.25
	return ay+float(HEIGHT[a.kind])-0.025>by and by+float(HEIGHT[b.kind])-0.025>ay

static func support_for(rec: Dictionary,r: Dictionary) -> String:
	if r.kind!="deck":
		return ""
	for id in rec:
		var base: Dictionary=rec[id]
		if base.get("support","")!="":
			continue
		var distance := absi(int(r.x)-int(base.x))+absi(int(r.z)-int(base.z))
		if base.kind=="deck" and distance==1 and int(base.y)==int(r.y):
			return id
		if base.kind=="wall" and distance==0 and int(r.y)-int(base.y)==8:
			return id
	return ""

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
	if state.occupied!="overworld" or not state.world().buildings.has("bench") or r.kind not in PIECES:
		return false
	var id:=key(int(r.x),int(r.z),int(r.y))
	var old:=existing(state)
	if not shape_valid(id,r) or old.has(id) or old.size()>=CAP or not can_pay(state,r.kind):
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
	if not state.spend(COST[r.kind]):
		return false
	if not state.world().has("construction"):
		state.world().construction={}
	state.world().construction[id]=r.duplicate()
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
	if state.occupied!="overworld" or not removable(rec,id):
		return false
	rec.erase(id)
	state.add("wood",1)
	return true
