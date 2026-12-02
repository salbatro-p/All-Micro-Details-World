extends Node3D
## Native first playable-loop candidate. Numbers are abstract gameplay units.
const TYPES=["wood","stone","fiber","berries","water","clay","quartz","ironOre","copperOre","sand","limestone","coal","seed","salvage"]
const COLORS={"wood":"#527b50","stone":"#a3a39d","fiber":"#8da64e","berries":"#a14b65","water":"#73bbdb","clay":"#b78061","quartz":"#ded7e6","ironOre":"#8c5946","copperOre":"#569c87","sand":"#d9c194","limestone":"#c7c4b2","coal":"#393846","seed":"#a3b466","salvage":"#d5aa65"}
const RENEW={"wood":360,"fiber":150,"berries":120,"water":60,"seed":180}
const STRUCTURES=["camp","farm","kiln","workshop","factory","generator","automation"]
var terrain
var data:Dictionary={}
var inventory:Dictionary={}
var built:Dictionary={}
var discovered:Dictionary={}
var removed:Dictionary={}
var structures:Array=[]
var health:float=100
var hunger:float=100
var thirst:float=100
var farm:Dictionary={"water":0,"seed":0,"progress":0,"harvest":0}
var nodes:Dictionary={}
var landmarks:Dictionary={}
var visuals:=Node3D.new()
var buildings:=Node3D.new()
var cached_center:=Vector2i(999999,999999)
var cached_tick:int=-1
var seed_value:int=0
var available:bool=false

func configure(t,s:int) -> bool:
	terrain=t
	seed_value=s
	var raw=JSON.parse_string(FileAccess.get_file_as_string("res://data/progression.json"))
	if not raw is Dictionary or not raw.has("recipes") or not raw.has("catalog"): return false
	data=raw
	add_child(visuals)
	add_child(buildings)
	available=true
	return true

func amount(k:String) -> int:
	return int(inventory.get(k,0))
func add(k:String,n:int) -> void:
	inventory[k]=amount(k)+n
func missing(need:Dictionary) -> PackedStringArray:
	var out:=PackedStringArray()
	for k in need:
		if amount(k)<int(need[k]): out.append("%s +%s"%[k,int(need[k])-amount(k)])
	return out
func spend(need:Dictionary) -> bool:
	if not missing(need).is_empty(): return false
	for k in need: add(k,-int(need[k]))
	return true

func sample_nodes(c:Vector2i) -> Array:
	var out:Array=[]
	# A compact curated starter field inside the guaranteed inland plateau.
	for i in range(TYPES.size()):
		for j in range(3):
			var x:float=6.0+float(i%5)*3.0
			var z:float=-12.0+float(floori(float(i)/5))*6.0+float(j)*1.6
			if terrain.cell_at(Vector3(x,0,z))==c:
				out.append({"id":"starter-%s-%s"%[i,j],"type":TYPES[i],"x":x,"z":z,"qty":16 if TYPES[i] in ["ironOre","copperOre"] else 8})
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash([seed_value,c.x,c.y,772])
	for i in range(5):
		var x:float=c.x*16+rng.randf_range(1,15)
		var z:float=c.y*16+rng.randf_range(1,15)
		if terrain.ground(x,z)<1.0 or Vector2(x,z).length()<5.0: continue
		var pool=["wood","stone","fiber","berries","water","quartz","ironOre","copperOre","clay","sand","coal","limestone","seed"]
		out.append({"id":"%s:%s:%s"%[c.x,c.y,i],"type":pool[rng.randi_range(0,pool.size()-1)],"x":x,"z":z,"qty":3})
	return out

func visible_node(r:Dictionary,tick:int) -> bool:
	return not removed.has(r.id) or (RENEW.has(r.type) and int(removed[r.id])<=tick)

func sync(p:Vector3,tick:int,force:bool=false) -> void:
	if not available: return
	var c:Vector2i=terrain.cell_at(p)
	if not force and c==cached_center and tick==cached_tick: return
	cached_center=c
	cached_tick=tick
	var wanted:Dictionary={}
	for x in range(c.x-1,c.x+2):
		for z in range(c.y-1,c.y+2):
			for r in sample_nodes(Vector2i(x,z)):
				if not visible_node(r,tick): continue
				wanted[r.id]=r
				if not nodes.has(r.id):
					var obj:=make_resource(r)
					visuals.add_child(obj)
					nodes[r.id]=obj
	for k in nodes.keys():
		if not wanted.has(k):
			nodes[k].queue_free()
			nodes.erase(k)
	landmarks=wanted

func material(c:String) -> StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color(c)
	m.roughness=.92
	return m
func shape(parent:Node3D,mesh:Mesh,pos:Vector3,c:String) -> MeshInstance3D:
	var inst:=MeshInstance3D.new()
	inst.mesh=mesh
	inst.material_override=material(c)
	inst.position=pos
	parent.add_child(inst)
	return inst
func box(parent:Node3D,size:Vector3,pos:Vector3,c:String) -> void:
	var mesh:=BoxMesh.new()
	mesh.size=size
	shape(parent,mesh,pos,c)
func cone(parent:Node3D,r:float,h:float,pos:Vector3,c:String) -> void:
	var mesh:=CylinderMesh.new()
	mesh.top_radius=0.08
	mesh.bottom_radius=r
	mesh.height=h
	mesh.radial_segments=7
	shape(parent,mesh,pos,c)
func make_resource(r:Dictionary) -> Node3D:
	var n:=Node3D.new()
	n.position=Vector3(r.x,terrain.ground(r.x,r.z),r.z)
	var c:String=COLORS.get(r.type,"#b9aa8d")
	if r.type=="wood":
		var trunk:=CylinderMesh.new()
		trunk.top_radius=.16
		trunk.bottom_radius=.27
		trunk.height=2.4
		trunk.radial_segments=6
		shape(n,trunk,Vector3(0,1.2,0),"#765746")
		cone(n,1.2,2.0,Vector3(0,2.4,0),c)
		cone(n,.85,1.8,Vector3(0,3.3,0),"#416a58")
	elif r.type in ["fiber","berries","seed"]:
		for i in range(3):
			cone(n,.24,.8,Vector3(i*.26-.26,.4,0),c)
	else:
		var rock:=SphereMesh.new()
		rock.radius=.44
		rock.height=.66
		rock.radial_segments=7
		rock.rings=4
		shape(n,rock,Vector3(0,.3,0),c)
	return n
func nearest(p:Vector3) -> Dictionary:
	var found:Dictionary={}
	var best:float=4.0
	for r in landmarks.values():
		var q:=Vector3(r.x,terrain.ground(r.x,r.z)+.6,r.z)
		var d:float=p.distance_to(q)
		if d<best:
			best=d
			found=r
	return found

func gather(p:Vector3,tick:int) -> String:
	if health<=0: return "Survival failed."
	var r:=nearest(p)
	if r.is_empty() or not visible_node(r,tick): return "Move within 4 m of a resource."
	removed[r.id]=tick+int(RENEW[r.type]) if RENEW.has(r.type) else -1
	add(r.type,int(r.qty))
	discovered[r.type]=true
	sync(p,tick,true)
	return "Gathered %s %s"%[r.qty,r.type]

func recipe(id:String) -> Dictionary:
	for r in data.get("recipes",[]):
		if r.id==id: return r
	return {}

func reasons(id:String,p:Vector3) -> PackedStringArray:
	var r:=recipe(id)
	if r.is_empty(): return PackedStringArray(["Unknown blueprint"])
	var why:=missing(r.need)
	for q in r.requires:
		if int(built.get(q,0))==0: why.append("Capability: "+str(q))
	if r.evidence!=null and not discovered.has(str(r.evidence)): why.append("Evidence: "+str(r.evidence))
	if id=="gateway": why.append("Native world transition not ported yet")
	if id in STRUCTURES:
		if p.y<1.0: why.append("Build on dry land")
		if absf(p.y-0.9-terrain.ground(p.x,p.z))>1.4: why.append("Stand on the surface")
		for q in terrain.deltas.keys():
			if Vector2(p.x-q.x,p.z-q.z).length()<3.0 and terrain.density(q)<=0.0 and terrain.baseline(q)>0.0:
				why.append("Excavated foundation: choose another site"); break
		if structures.size()>=128: why.append("Structure limit")
		for b in structures:
			if Vector2(p.x-b.x,p.z-b.z).length()<2.0: why.append("Clear nearby construction"); break
	return why

func craft(id:String,p:Vector3) -> String:
	if health<=0: return "Survival failed."
	var why:=reasons(id,p)
	if not why.is_empty(): return "; ".join(why)
	var r:=recipe(id)
	if not spend(r.need): return "Material ledger rejected"
	for k in r.out: add(k,int(r.out[k]))
	built[id]=int(built.get(id,0))+1
	if id in STRUCTURES:
		var row={"id":id,"x":p.x,"z":p.z,"y":p.y-0.9}
		structures.append(row)
		add_structure(row)
	return "Built "+id

func add_structure(row:Dictionary) -> void:
	var n:=Node3D.new()
	n.position=Vector3(row.x,row.y,row.z)
	buildings.add_child(n)
	if row.id=="camp":
		box(n,Vector3(1.5,.18,1.5),Vector3(0,.09,0),"#846d58")
		cone(n,.38,.9,Vector3(0,.5,0),"#d5aa65")
	elif row.id=="farm":
		box(n,Vector3(1.8,.2,1.8),Vector3(0,.1,0),"#765746")
		for x in [-.5,0,.5]:
			cone(n,.2,.55,Vector3(x,.4,0),"#638d69")
	else:
		box(n,Vector3(1.4,1.0,1.3),Vector3(0,.5,0),"#506d6d")
		box(n,Vector3(1.55,.15,1.45),Vector3(0,1.08,0),"#d5aa65")
	var label:=Label3D.new()
	label.text=row.id.capitalize()
	label.position.y=1.55
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size=40
	n.add_child(label)

func verify_quartz() -> String:
	if discovered.has("quartz.glass"): return "Observation already recorded."
	if amount("quartz")<1: return "Collect a quartz sample first."
	discovered["quartz.glass"]=true
	return "Quartz observation recorded (simplified evidence gate)."
func eat() -> String:
	if not spend({"berries":1}): return "No food."
	hunger=minf(100,hunger+20)
	return "Ate berries."
func drink() -> String:
	if not spend({"water":1}): return "No water."
	thirst=minf(100,thirst+30)
	return "Drank water (abstract game action)."
func supply() -> String:
	if int(built.get("farm",0))==0 or not spend({"water":2,"seed":1}): return "Need a farm, 2 water, 1 seed."
	farm.water+=2
	farm.seed+=1
	return "Farm supplied."
func harvest() -> String:
	if int(built.get("farm",0))==0: return "No farm built."
	var n:int=int(farm.harvest)
	add("berries",n)
	farm.harvest=0
	return "Harvested %s berries"%n
func step() -> void:
	if health<=0: return
	hunger=maxf(0,hunger-.018)
	thirst=maxf(0,thirst-.028)
	if hunger<=0 or thirst<=0: health=maxf(0,health-.05)
	if farm.water>=2 and farm.seed>0 and farm.harvest<=97:
		farm.progress+=1
		if farm.progress>=12:
			farm.progress=0
			farm.water-=2
			farm.seed-=1
			farm.harvest+=3

func serialize() -> Dictionary:
	return {"inventory":inventory,"built":built,"discovered":discovered,"removed":removed,"structures":structures,"health":health,"hunger":hunger,"thirst":thirst,"farm":farm}
func is_count(v) -> bool:
	return (v is float or v is int) and is_finite(float(v)) and float(v)==floorf(float(v)) and v>=0 and v<=1000000000
func restore(s:Dictionary) -> bool:
	for k in ["inventory","built","discovered","removed","farm"]:
		if not s.get(k) is Dictionary: return false
	for k in ["inventory","built"]:
		for v in s[k].values():
			if not is_count(v): return false
	for v in s.discovered.values():
		if v!=true: return false
	for v in s.removed.values():
		if v!=-1 and not is_count(v): return false
	for k in ["health","hunger","thirst"]:
		var v=s.get(k)
		if not (v is float or v is int) or not is_finite(float(v)) or v<0 or v>100: return false
	for k in ["water","seed","progress","harvest"]:
		if not is_count(s.farm.get(k)): return false
	if s.farm.progress>=12 or s.farm.harvest>100: return false
	if not s.get("structures") is Array or s.structures.size()>128: return false
	for b in s.structures:
		if not b is Dictionary or b.get("id") not in STRUCTURES: return false
		for k in ["x","y","z"]:
			var v=b.get(k)
			if not (v is float or v is int) or not is_finite(float(v)) or absf(float(v))>1000000: return false
	inventory=s.inventory.duplicate(true)
	built=s.built.duplicate(true)
	discovered=s.discovered.duplicate(true)
	removed=s.removed.duplicate(true)
	farm=s.farm.duplicate(true)
	structures=s.structures.duplicate(true)
	health=s.health
	hunger=s.hunger
	thirst=s.thirst
	for b in structures: add_structure(b)
	return true
