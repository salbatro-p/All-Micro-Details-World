extends Node3D
## Only the active world has detailed construction. Same dimensions and transform for ghost, overlap and installed body.
const Data = preload("res://construction/build_ledger.gd")
const Art = preload("res://presentation/art.gd")
const Solid = preload("res://physics/world_solids.gd")
const Geometry=preload("res://construction/p08_geometry.gd")
const Net=preload("res://construction/p08_network.gd")
var ghost:Node3D
var ghost_kind:=""
var link_source:=""
var item_index:=0
var moving_parts:Dictionary={}
var crop_parts:Dictionary={}
var station_labels:Dictionary={}
var flow_root:Node3D
var flow_nodes:Dictionary={}
var flow_signature:=""
var flow_left:=0.0
var flow_phase:=0.0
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
	ghost=Node3D.new()
	add_child(ghost)
	ghost.hide()
	flow_root=Node3D.new()
	flow_root.name="ResourceConnections"
	add_child(flow_root)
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
		ghost.hide()
	message=""
	timer=0.0
	return "Build mode on. Aim at a clear site." if active else "Build mode off."

static func dims(kind: String) -> Vector3:
	match kind:
		"deck": return Vector3(WIDTH,0.20,WIDTH)
		"wall": return Vector3(WIDTH,1.92,0.18)
		"ramp": return Vector3(1.87,0.14,2.11)
	return Vector3(WIDTH,float(Data.HEIGHT.get(kind,1.0)),WIDTH)

static func pose(r: Dictionary) -> Transform3D:
	var yaw:=Basis(Vector3.UP,float(r.rot)*PI/2.0)
	if Data.FAMILY.has(r.kind):return Transform3D(yaw,Data.origin(r))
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
	if pick.support=="" and (pick.kind=="deck" or Data.FAMILY.has(pick.kind)):
		for dy in [1,-1,2,-2,3,4,5,6,7,8]:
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
	if not Data.unlocked(game.state,r.kind):return "Complete the optics experiment and required kiln first."
	if not Net.can_install(game.state,r.kind):return "Station limit reached."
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
	if not Data.stability(rec,r):return "Support overloaded or chain too long."
	if game.water_at(pos+Vector3.UP*0.12):
		return "Keep the walking surface above the water."
	var form:=BoxShape3D.new()
	var query:=PhysicsShapeQueryParameters3D.new()
	query.collision_mask=63
	var shapes:Array=Geometry.parts(r.kind) if Data.FAMILY.has(r.kind) else [[Vector3.ZERO,dims(r.kind)]]
	for part:Array in shapes:
		form.size=(part[1]-Vector3.ONE*.035).max(Vector3.ONE*.005)
		query.shape=form
		query.transform=pose(r)*Transform3D(Basis.IDENTITY,part[0])
		if not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():return "Clear the site: a body or solid object overlaps it."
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
	update_flow(delta)
	var showing:bool=active and not game.shell.visible and not game.asag.visible
	for id:String in moving_parts.keys():
		var node:Node3D=moving_parts[id]
		if not is_instance_valid(node):
			moving_parts.erase(id)
			continue
		var station:Dictionary=Net.read(game.state).get("stations",{}).get(id,{})
		if not station.is_empty() and Net.ready(station):node.rotate_y(delta*2.0)
	for id:String in station_labels.keys():
		var label:Label3D=station_labels[id]
		if not is_instance_valid(label):
			station_labels.erase(id)
			continue
		var s:Dictionary=Net.read(game.state).get("stations",{}).get(id,{})
		if s.is_empty():continue
		var status:="RUNNING" if Net.ready(s) else ("SERVICE" if int(s.wear)>=100 else ("PAUSED" if not s.enabled else "WAITING"))
		var value:="%s · %s"%[Data.NAME[s.kind],status]
		if label.text!=value:label.text=value
		if crop_parts.has(id) and is_instance_valid(crop_parts[id]):
			var crop:Node3D=crop_parts[id]
			crop.visible=int(s.output.get("berries",0))>0 or int(s.input.get("berries",0))>0
			var target_scale:=1.0 if int(s.output.get("berries",0))>0 else .35
			crop.scale.y=move_toward(crop.scale.y,target_scale,delta*.8)
	preview.visible=showing and not Data.FAMILY.has(todo.get("kind",""))
	ghost.visible=showing and Data.FAMILY.has(todo.get("kind",""))
	preview_toe.visible=preview.visible and todo.get("kind","")=="ramp"
	if not showing:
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
	if Data.FAMILY.has(todo.kind):
		if ghost_kind!=todo.kind:
			for child:Node in ghost.get_children():
				ghost.remove_child(child)
				child.queue_free()
			for part:Array in Geometry.parts(todo.kind):Geometry.mesh(ghost,part,tint)
			ghost_kind=todo.kind
		ghost.transform=pose(todo)
		ghost.show()
		preview.hide()
	else:
		ghost.hide()
		preview.show()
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
	if not Data.removable(rec,id) or not Net.can_remove(game.state,id):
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
	return "Reclaimed: partial original materials recovered."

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
		KEY_N:
			select(Data.next_category(selected))
			return Data.NAME[Data.PIECES[selected]]
		KEY_C:
			select(selected+1)
			return Data.NAME[Data.PIECES[selected]]
		KEY_X:
			if pad:
				select(selected-1)
				return Data.NAME[Data.PIECES[selected]]
			return reclaim(aim_piece())
		KEY_V: return toggle_door(aim_piece())
		KEY_Y:
			item_index=(item_index+1)%Net.ITEMS.size()
			return "Selected transfer item: "+Net.ITEMS[item_index]
		KEY_T:
			var id:=aim_piece()
			if reachable_piece(id) and not Net.is_station(str(Data.existing(game.state)[id].kind)):
				return "Structure repaired." if Data.repair(game.state,id) else "No repair needed or materials missing."
			return station_action(key,id)
		KEY_P:
			var id:=aim_piece()
			if reachable_piece(id) and not Net.is_station(str(Data.existing(game.state)[id].kind)):
				return "%s | condition %d%%"%[Data.NAME[Data.existing(game.state)[id].kind],Data.condition(game.state,id)]
			return station_action(key,id)
		KEY_U,KEY_I,KEY_L,KEY_O,KEY_J: return station_action(key,aim_piece())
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
			moving_parts.erase(id)
			crop_parts.erase(id)
			station_labels.erase(id)
	for id in needed:
		if not bodies.has(id):
			spawn(id,needed[id])

func spawn(id: String,r: Dictionary) -> void:
	var body:=Solid.body(self,"FieldStructure")
	body.set_meta("construction_id",id)
	body.set_meta("construction_kind",r.kind)
	body.transform=pose(r)
	if Data.FAMILY.has(r.kind):
		var opened:bool=Net.read(game.state).get("doors",{}).get(id,false)
		var parts:Array=Geometry.parts(r.kind,opened)
		for i:int in range(parts.size()):
			var part:Array=parts[i]
			Solid.box(body,part[0],part[1])
			var mat:=StandardMaterial3D.new()
			mat.albedo_color=Geometry.color(r.kind,i)
			mat.roughness=.78
			Geometry.mesh(body,part,mat)
		if Net.is_station(r.kind):
			var label:=Label3D.new()
			label.position=Vector3(0,1.65,0)
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			label.font_size=28
			label.pixel_size=.003
			label.text=Data.NAME[r.kind]
			body.add_child(label)
			station_labels[id]=label
		if r.kind=="grow":
			var crops:=Node3D.new()
			body.add_child(crops)
			crops.position.y=.4
			for x:float in [-.50,0.,.50]:
				for z:float in [-.50,0.,.50]:
					Art.box(crops,Vector3(x,.12,z),Vector3(.12,.24,.12),"#456b36")
					Art.box(crops,Vector3(x,.25,z),Vector3(.25,.14,.25),"#79a74c")
			crop_parts[id]=crops
		if Net.is_station(r.kind) and r.kind not in ["chest","tank","grow"]:
			var wheel:=Node3D.new()
			body.add_child(wheel)
			wheel.position=Vector3(0,1.2,0)
			Art.box(wheel,Vector3.ZERO,Vector3(.75,.08,.14),"#9d784b")
			Art.box(wheel,Vector3.ZERO,Vector3(.14,.08,.75),"#627d7e")
			moving_parts[id]=wheel
		bodies[id]=body
		return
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

func reachable_piece(id:String)->bool:
	return Data.existing(game.state).has(id) and game.player.global_position.distance_to(Data.origin(Data.existing(game.state)[id]))<4.7

func door_prompt()->String:
	var id:=aim_piece()
	if not reachable_piece(id) or Data.existing(game.state)[id].kind!="door":return ""
	return "Close door" if Net.read(game.state).get("doors",{}).get(id,false) else "Open door"

func toggle_door(id:String)->String:
	if not reachable_piece(id) or Data.existing(game.state)[id].kind!="door":return "Aim at a nearby door."
	var r:Dictionary=Data.existing(game.state)[id]
	var opened:bool=not Net.read(game.state).get("doors",{}).get(id,false)
	var part:Array=Geometry.parts("door",opened)[3]
	var form:=BoxShape3D.new()
	form.size=part[1]
	var q:=PhysicsShapeQueryParameters3D.new()
	q.shape=form
	q.transform=pose(r)*Transform3D(Basis.IDENTITY,part[0])
	q.collision_mask=15
	if bodies.has(id):q.exclude=[bodies[id].get_rid()]
	if not get_world_3d().direct_space_state.intersect_shape(q,1).is_empty():return "Door swing blocked."
	Net.record(game.state).doors[id]=opened
	if bodies.has(id):
		remove_child(bodies[id])
		bodies[id].queue_free()
		bodies.erase(id)
	spawn(id,r)
	return "Door opened." if opened else "Door closed."

func station_action(key:int,id:String)->String:
	var stations:Dictionary=Net.read(game.state).get("stations",{})
	if not reachable_piece(id) or not stations.has(id):return "Aim at a nearby station."
	var s:Dictionary=stations[id]
	var item:String=Net.ITEMS[item_index]
	match key:
		KEY_P:return "%s | In %s | Out %s | Wear %d | Links %d"%[Data.NAME[s.kind],str(s.input),str(s.output),int(s.wear),Net.read(game.state).links.size()]
		KEY_J:return "Stored power dissipated." if Net.discharge(game.state,id) else "No stored power."
		KEY_U:return "Deposited 1 "+item if Net.deposit(game.state,id,item,1) else "Deposit rejected: "+item
		KEY_I:return "Withdrew 1 "+item if Net.withdraw(game.state,id,item,1) else "Nothing available to withdraw: "+item
		KEY_T:return "Station serviced." if Net.service(game.state,id) else "Service needs 1 stone and wear."
		KEY_O:
			s.enabled=not s.enabled
			return "Station enabled." if s.enabled else "Station paused."
		KEY_L:
			if link_source.is_empty():
				link_source=id
				return "Source selected. Aim at destination and press L."
			var source:=link_source
			link_source=""
			return "Link updated: "+item if Net.link(game.state,source,id,item) else "Link rejected: ports, range or fiber cost."
	return str(s)

func update_flow(delta:float)->void:
	if not is_instance_valid(flow_root):return
	var r:=Net.read(game.state)
	flow_left-=delta
	flow_phase=fmod(flow_phase+delta*.45,1.0)
	if flow_left<=0.0:
		flow_left=.3
		var available:Array=[]
		for e:Array in r.get("links",[]):
			if bodies.has(e[0]) and bodies.has(e[1]):available.append(e)
		var signature:=str(available)
		if signature!=flow_signature:
			flow_signature=signature
			for child:Node in flow_root.get_children():
				flow_root.remove_child(child)
				child.queue_free()
			flow_nodes.clear()
			for e:Array in available:
				var a:Vector3=bodies[e[0]].position+Vector3.UP*.8
				var b:Vector3=bodies[e[1]].position+Vector3.UP*.8
				var span:=b-a
				if span.length()<.02:continue
				var material:=StandardMaterial3D.new()
				material.albedo_color=Color("#56b8d1") if e[2]=="water" else (Color("#d9b65b") if e[2]=="power" else Color("#a6a194"))
				var pipe:=MeshInstance3D.new()
				var tube:=CylinderMesh.new()
				tube.top_radius=.025
				tube.bottom_radius=.025
				tube.height=span.length()
				tube.radial_segments=6
				pipe.mesh=tube
				pipe.material_override=material
				flow_root.add_child(pipe)
				pipe.position=a.lerp(b,.5)
				pipe.basis=Basis(Quaternion(Vector3.UP,span.normalized()))
				var pulse:=MeshInstance3D.new()
				var ball:=SphereMesh.new()
				ball.radius=.075
				ball.height=.15
				ball.radial_segments=8
				ball.rings=4
				pulse.mesh=ball
				pulse.material_override=material
				flow_root.add_child(pulse)
				flow_nodes[str(e)]={"pulse":pulse,"a":a,"b":b}
	for key:String in flow_nodes:
		var item:Dictionary=flow_nodes[key]
		var pulse:MeshInstance3D=item.pulse
		pulse.visible=int(r.get("flow",{}).get(key,0))>0
		if pulse.visible:pulse.position=Vector3(item.a).lerp(Vector3(item.b),flow_phase)
