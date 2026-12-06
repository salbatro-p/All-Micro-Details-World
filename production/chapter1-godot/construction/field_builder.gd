extends Node3D
## Only the active world has detailed construction. Same dimensions and transform for ghost, overlap and installed body.
const Data = preload("res://construction/build_ledger.gd")
const Art = preload("res://presentation/art.gd")
const Solid = preload("res://physics/world_solids.gd")
const WIDTH := 1.98
const ROOF_MARGIN := 0.03
var game: Node3D
var active := false
var selected := 0
var orientation := 0
var offset := 0
var todo: Dictionary = {}
var preview: MeshInstance3D
var preview_toe: MeshInstance3D
var tint: StandardMaterial3D
var message := ""
var timer := 0.0
var preview_checked := false
var cached_meshes: Dictionary = {}
var bodies: Dictionary = {}
var window := Vector2i(999999,999999)

func setup(host: Node3D) -> void:
	name="ModularConstruction"
	game=host
	preview=MeshInstance3D.new()
	tint=StandardMaterial3D.new()
	tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	tint.albedo_color=Color(0.27,0.92,0.72,0.45)
	preview.material_override=tint
	preview.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	preview.hide()
	add_child(preview)
	preview_toe=MeshInstance3D.new()
	var foot:=BoxMesh.new()
	foot.size=Vector3(1.83,0.075,0.66)
	preview_toe.mesh=foot
	preview_toe.material_override=tint
	preview_toe.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	preview_toe.hide()
	add_child(preview_toe)
	refresh_window(true)

func toggle() -> String:
	if game.state.occupied!="overworld":
		return "Build on the first shore in this trial."
	if not game.state.world().buildings.has("bench"):
		return "Build a workbench to unlock modular building."
	active=not active
	preview_checked=false
	if not active:
		preview.hide()
		preview_toe.hide()
	message=""
	timer=0.0
	return "Build mode on. Aim at a clear site." if active else "Build mode off."

static func dims(kind: String) -> Vector3:
	match kind:
		"deck": return Vector3(WIDTH,0.20,WIDTH)
		"wall": return Vector3(WIDTH,1.92,0.18)
		"ramp": return Vector3(1.87,0.14,2.11)
	return Vector3.ONE

static func pose(r: Dictionary) -> Transform3D:
	var yaw:=Basis(Vector3.UP,float(r.rot)*PI/2.0)
	var local:=Basis(Vector3.RIGHT,0.37) if r.kind=="ramp" else Basis.IDENTITY
	var center_y:=0.445 if r.kind=="ramp" else (0.96 if r.kind=="wall" else 0.10)
	return Transform3D(yaw*local,Data.origin(r)+Vector3.UP*center_y)

static func toe(r: Dictionary) -> Transform3D:
	var yaw:=Basis(Vector3.UP,float(r.rot)*PI/2.0)
	return Transform3D(yaw*Basis(Vector3.RIGHT,0.28),Data.origin(r)+yaw*Vector3(0,0.015,1.235))

func loaded(x: float,z: float) -> bool:
	return game.chunks.has(Vector2i(floori(x/16.0),floori(z/16.0)))

func terrain(x: float,z: float,top: float) -> Dictionary:
	if not loaded(x,z):
		return {}
	var q:=PhysicsRayQueryParameters3D.create(Vector3(x,top,z),Vector3(x,top-9.0,z),32)
	return get_world_3d().direct_space_state.intersect_ray(q)

func target() -> Dictionary:
	var heading: Vector3=-game.camera.global_basis.z
	var dir:=Vector2(heading.x,heading.z).normalized()
	if dir.length_squared()<0.01:
		var f: Vector3=-game.avatar.global_basis.z
		dir=Vector2(f.x,f.z).normalized()
	var at:=Vector2(game.player.position.x,game.player.position.z)+dir*3.38
	var x:=roundi(at.x/Data.GAP)
	var z:=roundi(at.y/Data.GAP)
	var base := terrain(float(x)*Data.GAP,float(z)*Data.GAP,game.player.position.y+3.0)
	var height: float=base.position.y if base.has("position") else game.player.position.y
	for dx in [-0.87,0.87]:
		for dz in [-0.87,0.87]:
			var corner:=terrain(float(x)*Data.GAP+dx,float(z)*Data.GAP+dz,game.player.position.y+3.0)
			if corner.has("position"):
				height=maxf(height,corner.position.y)
	var y:=ceili((height+0.027)*4.0)+offset*2
	var pick:=Data.entry(Data.PIECES[selected],x,z,y,orientation)
	var rec:=Data.existing(game.state)
	pick.support=Data.support_for(rec,pick)
	if pick.kind=="deck" and pick.support=="":
		for dy in [1,-1,2,-2,3,4]:
			var snap:=Data.entry(pick.kind,x,z,y+dy,orientation)
			var pin:=Data.support_for(rec,snap)
			if pin!="" and float(y+dy)*0.25>height+0.015:
				snap.support=pin
				pick=snap
				break
	return pick

func check(r: Dictionary) -> String:
	var id:=Data.key(r.x,r.z,r.y)
	if not Data.shape_valid(id,r):
		return "Outside supported build range."
	if game.state.occupied!="overworld" or not game.state.world().buildings.has("bench"):
		return "First build a workbench in the overworld."
	if is_instance_valid(game.stone_relay) and not game.stone_relay.permits_build(r):
		return "Keep the stone relay walkway clear. Put a ramp facing north in the brass slot."
	var pos:=Data.origin(r)
	var feet: Vector3=game.player.global_position
	if feet.distance_to(pos)>5.05 or absf(feet.y-pos.y)>2.55:
		return "Too far to reach."
	for yield_node: Array in game.STARTER:
		if absf(pos.x-float(yield_node[0]))<1.28 and absf(pos.z-float(yield_node[1]))<1.28:
			return "Leave access to the field resource."
	var rec:=Data.existing(game.state)
	if rec.has(id) or rec.size()>=Data.CAP:
		return "Space occupied or build limit reached."
	for other: Dictionary in rec.values():
		if Data.overlap(r,other):
			return "Module overlaps another piece."
	var heights: Array[float]=[]
	for dx in [-0.87,0.0,0.87]:
		for dz in [-0.87,0.0,0.87]:
			var p:=Vector2(pos.x+dx,pos.z+dz)
			if Data.protected_site(game.state,p):
				return "Keep the story and workshop approaches open."
			if not loaded(p.x,p.y):
				return "Wait for the surrounding terrain."
			var hit:=terrain(p.x,p.y,pos.y+2.1)
			if hit.is_empty():
				return "No reliable ground under the footprint."
			var got: Vector3=hit.position
			heights.append(got.y)
			if got.y>pos.y+0.04:
				return "The site is buried or too steep."
			if r.support=="" and (got.y<0.20 or hit.normal.y<0.78):
				return "This footing needs dry, stable ground."
	if r.kind=="ramp":
		var low:=pos+Basis(Vector3.UP,float(r.rot)*PI/2.0)*Vector3(0,0,1.12)
		var lip:=terrain(low.x,low.z,pos.y+1.8)
		if lip.is_empty() or pos.y+0.105-float(lip.position.y)>0.265:
			return "Turn the ramp so its low end meets the ground."
	if r.support=="" and pos.y-float(heights.min())>0.58:
		return "Lower the part, or snap a deck to a built support."
	if r.support!="" and (not rec.has(r.support) or Data.support_for({r.support:rec[r.support]},r)!=r.support):
		return "Support changed. Aim again."
	if game.water_at(pos+Vector3.UP*0.12):
		return "Keep the walking surface above the water."
	var form:=BoxShape3D.new()
	form.size=dims(r.kind)-Vector3.ONE*0.045
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=form
	query.transform=pose(r)
	query.collision_mask=63
	if not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
		return "Clear the site: a body or solid object overlaps it."
	var sight:=PhysicsRayQueryParameters3D.create(feet+Vector3.UP*1.31,pose(r).origin+Vector3.UP*0.12,33)
	sight.exclude=[game.player.get_rid()]
	if not get_world_3d().direct_space_state.intersect_ray(sight).is_empty():
		return "A solid surface blocks the placement line."
	if r.kind=="ramp":
		var lead:=toe(r)
		var form_toe:=BoxShape3D.new()
		form_toe.size=Vector3(1.83,0.075,0.66)
		query.shape=form_toe
		query.transform=lead
		for hit in get_world_3d().direct_space_state.intersect_shape(query,12):
			if (int(hit.collider.collision_layer)&32)==0:
				return "Keep the ramp entry clear of bodies and structures."
		for side in [-0.85,0.85]:
			var end:=lead*Vector3(side,0.0,0.31)
			if Data.protected_site(game.state,Vector2(end.x,end.z)):
				return "Keep the ramp entry clear of protected ground."
	if not Data.can_pay(game.state,r.kind):
		var shortages:=PackedStringArray()
		for item in Data.COST[r.kind]:
			var cost: int=Data.COST[r.kind][item]-game.state.count(item)
			if cost>0:
				shortages.append("%d %s" % [cost,item])
		return "Need "+", ".join(shortages)+" from the pack."
	return ""

func select(kind_index: int) -> void:
	selected=posmod(kind_index,Data.PIECES.size())
	preview_checked=false
	timer=0.0

func hint() -> String:
	return message

func tick(delta: float) -> void:
	refresh_window()
	preview.visible=active and not game.shell.visible and not game.asag.visible
	preview_toe.visible=preview.visible and todo.get("kind","")=="ramp"
	if not preview.visible:
		preview_checked=false
		return
	timer-=delta
	if timer>0.0:
		return
	timer=0.075
	todo=target()
	message=check(todo)
	preview_checked=true
	if not cached_meshes.has(todo.kind):
		var mesh:=BoxMesh.new()
		mesh.size=dims(todo.kind)
		cached_meshes[todo.kind]=mesh
	preview.mesh=cached_meshes[todo.kind]
	preview.transform=pose(todo)
	preview_toe.visible=todo.kind=="ramp"
	if preview_toe.visible:
		preview_toe.transform=toe(todo)
	tint.albedo_color=Color(0.24,0.88,0.71,0.47) if message=="" else Color(0.94,0.29,0.19,0.58)

func commit(r: Dictionary) -> String:
	preview_checked=false
	timer=0.0
	var reason:=check(r)
	if reason!="":
		return reason
	if not Data.attach_record(game.state,r):
		return "Site changed; nothing was spent."
	refresh_window(true)
	game.soundscape.reward(true)
	return "%s built." % Data.NAME[r.kind]

func aim_piece() -> String:
	var eye: Vector3=game.camera.global_position
	var finish: Vector3=eye-game.camera.global_basis.z*8.1
	var q:=PhysicsRayQueryParameters3D.create(eye,finish,33)
	var hit:=get_world_3d().direct_space_state.intersect_ray(q)
	return str(hit.collider.get_meta("construction_id","")) if hit.has("collider") else ""

func reclaim(id: String) -> String:
	preview_checked=false
	timer=0.0
	var rec:=Data.existing(game.state)
	if not rec.has(id):
		return "Aim at the piece you want to reclaim."
	if not Data.removable(rec,id):
		return "Remove supported pieces first."
	var element: Dictionary=rec[id]
	var pos:=Data.origin(element)
	if game.player.position.distance_to(pos)>4.7:
		return "Move closer before reclaiming."
	var form:=BoxShape3D.new()
	form.size=dims(element.kind)+Vector3(0.08,0.24,0.08)
	var q:=PhysicsShapeQueryParameters3D.new()
	q.shape=form
	q.transform=pose(element)
	q.collision_mask=14
	if not get_world_3d().direct_space_state.intersect_shape(q,1).is_empty():
		return "Move bodies off the piece before reclaiming."
	if not Data.recycle(game.state,id):
		return "Cannot reclaim this support."
	refresh_window(true)
	return "Reclaimed: recovered 1 wood."

func input(key: int,pad: bool) -> String:
	match key:
		KEY_E: return commit(target())
		KEY_R,KEY_G:
			orientation=(orientation+1)%4
			preview_checked=false
			timer=0.0
			return "Turned 90 degrees."
		KEY_Q,KEY_F5:
			offset=(offset+1)%5
			preview_checked=false
			timer=0.0
			return "Height offset %.1fm." % (offset*0.5)
		KEY_1,KEY_2,KEY_3:
			select(key-KEY_1)
			return Data.NAME[Data.PIECES[selected]]
		KEY_C:
			select(selected+1)
			return Data.NAME[Data.PIECES[selected]]
		KEY_X:
			if pad:
				select(selected-1)
				return Data.NAME[Data.PIECES[selected]]
			return reclaim(aim_piece())
		KEY_M:
			if pad:
				return reclaim(aim_piece())
	return ""

func refresh_window(force: bool=false) -> void:
	var p: Vector3=game.player.position
	var area:=Vector2i(floori(p.x/8.0),floori(p.z/8.0))
	if area==window and not force:
		return
	window=area
	var anchor:=Vector2(area)*8.0
	var needed:={}
	for id in Data.existing(game.state):
		var e: Dictionary=Data.existing(game.state)[id]
		var o:=Data.origin(e)
		if Vector2(o.x,o.z).distance_to(anchor)<49.0:
			needed[id]=e
	for id in bodies.keys():
		if not needed.has(id):
			remove_child(bodies[id])
			bodies[id].queue_free()
			bodies.erase(id)
	for id in needed:
		if not bodies.has(id):
			spawn(id,needed[id])

func spawn(id: String,r: Dictionary) -> void:
	var body:=Solid.body(self,"FieldStructure")
	body.set_meta("construction_id",id)
	body.set_meta("construction_kind",r.kind)
	body.transform=pose(r)
	var box:=dims(r.kind)
	Solid.box(body,Vector3.ZERO,box)
	if r.kind=="wall":
		Art.box(body,Vector3.ZERO,box*Vector3(0.98,0.97,0.90),"#655143")
		for j in range(10):
			Art.box(body,Vector3(-0.887+j*0.197,0,0.096),Vector3(0.178,1.87,0.035),"#927756" if j%3==1 else "#806346")
		for h in [-0.59,0.58]:
			Art.box(body,Vector3(0,h,-0.135),Vector3(1.95,0.12,0.12),"#59473a",0.2)
	else:
		Art.box(body,Vector3(0,-0.017,0),box*Vector3(0.99,0.82,0.99),"#604b3c")
		for j in range(8):
			var pos: float=(float(j)-3.5)*box.z/8.0
			Art.box(body,Vector3(0,box.y*0.45,pos),Vector3(box.x*0.99,0.022,box.z/8.0-0.014),"#a68b5e" if j%3==1 else "#8f734f")
		for x in [-0.82,0.82]:
			Art.box(body,Vector3(x,-0.105,0),Vector3(0.105,0.13,box.z*0.97),"#584c41",0.25)
	if r.kind=="ramp":
		var t:=Node3D.new()
		body.add_child(t)
		t.transform=body.transform.affine_inverse()*toe(r)
		Art.box(t,Vector3.ZERO,Vector3(1.83,0.075,0.66),"#91764f")
		var end:=CollisionShape3D.new()
		var foot_shape:=BoxShape3D.new()
		foot_shape.size=Vector3(1.83,0.075,0.66)
		end.shape=foot_shape
		end.transform=t.transform
		body.add_child(end)
	bodies[id]=body
