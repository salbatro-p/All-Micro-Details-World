extends SceneTree
const Data=preload("res://construction/build_ledger.gd")
const Net=preload("res://construction/p08_network.gd")
const Geo=preload("res://construction/p08_geometry.gd")
const ModuleArt=preload("res://construction/p08_art.gd")
const Motion=preload("res://physics/player_motion.gd")
const Builder=preload("res://construction/field_builder.gd")
const State=preload("res://state.gd")
var errors:Array[String]=[]
var checks:=0
class Fixture extends Node3D:
	const STARTER:Array=[]
	var state:RefCounted
	var player:CharacterBody3D
	var stone_relay:Node3D
	var chunks:Dictionary={}
	func water_at(_p:Vector3)->bool:return false
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:errors.append(label)
# Compare logical state recursively: JSON numbers may round-trip as floats.
# Keep exact numeric equality (no tolerance for integer resource quantities).
func difference(a:Variant,b:Variant,path:String="root")->String:
	if (a is int or a is float) and (b is int or b is float):
		return "" if float(a)==float(b) else "%s: %s != %s"%[path,str(a),str(b)]
	if a is Dictionary and b is Dictionary:
		if a.size()!=b.size():return path+": dictionary size"
		for k in a:
			if not b.has(k):return path+"/"+str(k)+": missing"
			var detail:=difference(a[k],b[k],path+"/"+str(k))
			if not detail.is_empty():return detail
		return ""
	if a is Array and b is Array:
		if a.size()!=b.size():return path+": array size"
		for i:int in range(a.size()):
			var detail:=difference(a[i],b[i],path+"/"+str(i))
			if not detail.is_empty():return detail
		return ""
	return "" if a==b else "%s: %s != %s"%[path,str(a),str(b)]
func _initialize()->void:call_deferred("run")
func place(s:RefCounted,kind:String,x:int,z:int,y:int,rot:int=0,support:String="")->String:
	var id:=Data.key(x,z,y)
	check(Data.attach_record(s,Data.entry(kind,x,z,y,rot,support)),"place "+kind+" "+id)
	return id
func run()->void:
	var s:=State.new()
	s.start(54321)
	s.world().buildings={"bench":true,"kiln":true}
	for item:String in ["wood","stone","fiber","ceramic","glass","clay","berries","water"]:s.add(item,1000)
	check(Data.PIECES.size()==28,"28 catalog pieces")
	for kind:String in Data.PIECES:
		if Data.FAMILY.has(kind):check(not Geo.parts(kind).is_empty(),"geometry "+kind)
	check(not Data.attach_record(s,Data.entry("drive",100,100,8,0)),"scientific gate")
	s.knowledge.optics_tested=true
	# 8×8 modular foundation facility, 6 stations, upper level and doorway.
	# Ledger fixture coordinates are not a terrain placement certification.
	for z:int in range(100,108):
		for x:int in range(100,108):place(s,"foundation",x,z,8)
	var station:Dictionary={}
	for row:Array in [["chest",100,100],["drive",101,100],["tank",102,100],["pump",103,100],["grow",104,100],["processor",102,101]]:
		station[row[0]]=place(s,row[0],row[1],row[2],9,0,Data.key(row[1],row[2],8))
	var door:=place(s,"door",100,104,9,0,Data.key(100,104,8))
	var column:=place(s,"stone_column",101,104,9,0,Data.key(101,104,8))
	var upper:=place(s,"ceramic_floor",101,104,17,0,column)
	var stair:=place(s,"stairs",102,104,9,0,Data.key(102,104,8))
	var landing:=place(s,"floor",102,103,13,0,stair)
	place(s,"window",103,104,9,0,Data.key(103,104,8))
	place(s,"stone_panel",104,104,9,0,Data.key(104,104,8))
	place(s,"fence",105,104,9,0,Data.key(105,104,8))
	check(Data.existing(s).size()==78,"large facility record count")
	check(Data.valid(Data.existing(s)),"support and interference save validator")
	var wood_before:=s.count("wood")
	check(not Data.attach_record(s,Data.entry("chest",100,100,9,0)) and s.count("wood")==wood_before,"duplicate no spend")
	check(not Data.recycle(s,column),"cannot remove loaded column")
	check(not Data.recycle(s,Data.key(100,100,8)),"cannot remove loaded foundation")
	check(Net.link(s,station.drive,station.pump,"power"),"drive to pump")
	check(Net.link(s,station.drive,station.processor,"power"),"drive to processor")
	check(Net.link(s,station.tank,station.pump,"water"),"tank to pump")
	check(Net.link(s,station.pump,station.grow,"water"),"pump to grow")
	check(not Net.link(s,station.tank,station.processor,"water"),"incompatible port rejected")
	check(not Net.link(s,station.drive,station.drive,"power"),"self link rejected")
	check(Net.deposit(s,station.drive,"wood",20),"fuel debit")
	check(Net.deposit(s,station.tank,"water",20),"water debit")
	check(Net.deposit(s,station.grow,"berries",12),"seed debit")
	check(Net.deposit(s,station.processor,"clay",10),"clay debit")
	check(not Net.deposit(s,station.drive,"power",1),"no bag power")
	check(not Net.deposit(s,station.tank,"water",-1),"negative rejected")
	check(not Data.recycle(s,station.drive),"stock/link prevents dismantling")
	var before:=s.snapshot()
	var step:=State.new()
	check(step.restore(JSON.parse_string(JSON.stringify(before))),"restore full network from JSON")
	var t:=Time.get_ticks_usec()
	s.advance(200)
	var elapsed:=Time.get_ticks_usec()-t
	for i:int in range(200):step.advance(1)
	var diff:=difference(s.snapshot(),step.snapshot())
	check(diff.is_empty(),"batch equals individual earned ticks: "+diff)
	var network:=Net.read(s)
	check(network.stations[station.drive].cycles>0,"drive produced")
	check(network.stations[station.pump].cycles>0,"pump operated")
	check(network.stations[station.grow].cycles>0,"crop grown")
	check(network.stations[station.processor].cycles>0,"processor operated")
	var berry_stock:int=int(network.stations[station.grow].output.get("berries",0))
	var bag_before:=s.count("berries")
	check(berry_stock>0 and Net.withdraw(s,station.grow,"berries",berry_stock),"withdraw crop output")
	check(s.count("berries")==bag_before+berry_stock and not Net.withdraw(s,station.grow,"berries",101),"withdraw bounded no duplication")
	check(Net.service(s,station.drive),"paid station service")
	Net.record(s).doors[door]=true
	var restored:=State.new()
	check(restored.restore(JSON.parse_string(JSON.stringify(s.snapshot()))),"save resume facility")
	check(Net.read(restored).doors[door]==true,"door state persisted")
	var corrupt:=s.snapshot()
	corrupt.worlds.overworld.p08.stations[station.drive].input["wood"]=-1
	check(not restored.restore(corrupt),"negative stock save rejected")
	var old:=State.new()
	old.start(54321)
	check(restored.restore(old.snapshot()),"legacy save without P08")
	# Spawn the actual production module bodies in an isolated flat physics world.
	var host:=Fixture.new()
	host.state=s
	root.add_child(host)
	var builder:=Builder.new()
	builder.game=host
	host.add_child(builder)
	host.player=CharacterBody3D.new()
	host.add_child(host.player)
	host.player.position=Vector3(218,2.25,220)
	for z:int in range(11,16):
		for x:int in range(11,16):host.chunks[Vector2i(x,z)]=true
	var terrain:=StaticBody3D.new()
	terrain.collision_layer=32
	host.add_child(terrain)
	var ground_shape:=CollisionShape3D.new()
	var ground_box:=BoxShape3D.new()
	ground_box.size=Vector3(100,2,100)
	ground_shape.shape=ground_box
	terrain.add_child(ground_shape)
	terrain.position=Vector3(210,1,210)
	for id:String in Data.existing(s):builder.spawn(id,Data.existing(s)[id])
	await physics_frame
	await physics_frame
	check(builder.bodies.size()==78,"78 actual production bodies instantiated")
	var meshes:=0
	for id:String in builder.bodies:
		var node:MeshInstance3D=builder.bodies[id].get_node_or_null("P08Art")
		if node!=null and node.mesh!=null and node.mesh.get_surface_count()>0:meshes+=1
	check(meshes==78,"78 native cached art meshes")
	check(ModuleArt.build("foundation")==ModuleArt.build("foundation"),"mesh cache reuse")
	var check_at:=Data.entry("foundation",110,110,9,0)
	check(builder.check(check_at).is_empty(),"placement actual physics clear site")
	var invalid:=Data.entry("foundation",110,110,17,0)
	check(not builder.check(invalid).is_empty(),"floating placement rejected")
	var door_ray:=PhysicsRayQueryParameters3D.create(Vector3(200,3.15,205.9),Vector3(200,3.15,208.1),1)
	check(host.get_world_3d().direct_space_state.intersect_ray(door_ray).is_empty(),"open doorway clears center")
	Net.record(s).doors[door]=false
	builder.remove_child(builder.bodies[door])
	builder.bodies[door].queue_free()
	builder.bodies.erase(door)
	builder.spawn(door,Data.existing(s)[door])
	await physics_frame
	await physics_frame
	check(not host.get_world_3d().direct_space_state.intersect_ray(door_ray).is_empty(),"closed door blocks center")
	var stair_parts:=Geo.parts("stairs")
	check(stair_parts.size()==8 and is_equal_approx(float(stair_parts[7][1].y),1.0),"stair treads")
	var first_step:=PhysicsRayQueryParameters3D.create(Vector3(204,5,208.875),Vector3(204,2.2,208.875),1)
	var top_step:=PhysicsRayQueryParameters3D.create(Vector3(204,5,207.125),Vector3(204,2.2,207.125),1)
	var first_hit:=host.get_world_3d().direct_space_state.intersect_ray(first_step)
	var top_hit:=host.get_world_3d().direct_space_state.intersect_ray(top_step)
	check(not first_hit.is_empty() and not top_hit.is_empty() and float(top_hit.position.y)>float(first_hit.position.y)+.7,"real stair collision rises")
	# Actual gameplay capsule and motor walk up and back down the stair flight.
	host.player.collision_layer=2
	host.player.collision_mask=1
	var capsule:=CapsuleShape3D.new()
	capsule.radius=.32
	capsule.height=1.8
	var collider:=CollisionShape3D.new()
	collider.shape=capsule
	collider.position.y=.9
	host.player.add_child(collider)
	var motor:=Motion.new()
	motor.configure(host.player)
	host.player.position=Vector3(204,2.29,209.5)
	host.player.velocity=Vector3.ZERO
	for i:int in range(18):
		await physics_frame
		motor.simulate(host.player,Vector2.ZERO,false,false,1.0/60.0)
	var max_y:=host.player.position.y
	for i:int in range(85):
		await physics_frame
		motor.simulate(host.player,Vector2(0,-1),false,false,1.0/60.0,.45)
		max_y=maxf(max_y,host.player.position.y)
	check(max_y>=3.18,"native player motor ascends stairs")
	check(host.player.position.z<207.0 and host.player.position.y>=3.15,"native player reaches upper landing")
	for i:int in range(85):
		await physics_frame
		motor.simulate(host.player,Vector2(0,1),false,false,1.0/60.0,.45)
	check(host.player.position.z>209.0 and host.player.position.y<2.65,"native player descends stair route")
	host.queue_free()
	# Isolated structural wear, repair and overload checks do not alter the facility test.
	var repair_state:=State.new()
	repair_state.start(54321)
	repair_state.world().buildings["bench"]=true
	repair_state.add("stone",100)
	repair_state.add("wood",100)
	var footing:=place(repair_state,"foundation",200,200,8)
	var pole:=place(repair_state,"column",200,200,9,0,footing)
	repair_state.advance(600)
	check(Data.condition(repair_state,footing)==99 and Data.condition(repair_state,pole)==98,"earned structural wear")
	var repair_stock:=repair_state.count("wood")
	check(Data.repair(repair_state,pole) and Data.condition(repair_state,pole)==100 and repair_state.count("wood")==repair_stock-1,"paid structural repair")
	check(not Data.repair(repair_state,pole),"no repeat repair debit")
	var structural_restore:=State.new()
	check(structural_restore.restore(JSON.parse_string(JSON.stringify(repair_state.snapshot()))) and Data.condition(structural_restore,footing)==99,"condition save restore")
	var chain:Dictionary={}
	for i:int in range(9):
		var id:=Data.key(200,200,8+i*8)
		chain[id]=Data.entry("column",200,200,8+i*8,0,Data.key(200,200,8+(i-1)*8) if i>0 else "")
	check(not Data.stability(chain,Data.entry("column",200,200,80,0,Data.key(200,200,72))),"excessive support depth rejected")
	# Maximum supported station count, multiple independent real recipe chains.
	var stress:Dictionary={"cursor":0,"stations":{},"links":[],"doors":{}}
	for i:int in range(16):
		for kind:String in ["drive","tank","pump","grow"]:
			var id:="%d-%s"%[i,kind]
			var input:Dictionary={"wood":100} if kind=="drive" else ({"water":100} if kind=="tank" else ({"berries":100} if kind=="grow" else {}))
			stress.stations[id]={"kind":kind,"input":input,"output":{},"wear":0,"cycles":0,"enabled":true}
		stress.links.append(["%d-drive"%i,"%d-pump"%i,"power"])
		stress.links.append(["%d-tank"%i,"%d-pump"%i,"water"])
		stress.links.append(["%d-pump"%i,"%d-grow"%i,"water"])
	var stress_start:=Time.get_ticks_usec()
	Net.advance(stress,600)
	var stress_us:=Time.get_ticks_usec()-stress_start
	check(stress.stations.size()==64,"64 concurrent station fixture")
	for i:int in range(16):
		check(int(stress.stations["%d-grow"%i].cycles)>0,"concurrent grow chain "+str(i))
	var report:Dictionary={"stress_station_count":64,"stress_600_tick_us":stress_us,"stair_max_y":max_y,"checks":checks,"failures":errors,"facility_modules":Data.existing(s).size(),"station_count":network.stations.size(),"links":network.links.size(),"batch_200_tick_us":elapsed,"scope":"ledger, real modular static bodies and isolated placement/collision fixture; not full world playthrough"}
	var f:=FileAccess.open("res://qa-reports/p08.json",FileAccess.WRITE)
	if f!=null:f.store_string(JSON.stringify(report,"\t"))
	print("P08_SUMMARY ",JSON.stringify(report))
	quit(0 if errors.is_empty() and f!=null else 1)
