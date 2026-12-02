extends SceneTree
const Data = preload("res://construction/build_ledger.gd")
const State = preload("res://state.gd")
const Checkpoint = preload("res://checkpoint.gd")
const Solid = preload("res://physics/world_solids.gd")
var game: Node3D
var total:=0
var failures:=0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,why: String) -> void:
	total+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",why)

func place(at: Vector2,yaw: float) -> void:
	game.player.position=Vector3(at.x,game.ground(at.x,at.y)+0.11,at.y)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.yaw.rotation.y=yaw
	game.avatar.rotation.y=yaw
	game.refresh_window()
	game.builder.refresh_window(true)
	for i in range(28):
		await physics_frame

func find_cell(kind: int) -> Dictionary:
	game.builder.select(kind)
	game.builder.offset=0
	for c in [Vector2(-14,-2),Vector2(-14,4),Vector2(-12,4),Vector2(-16,2),Vector2(-12,-4),Vector2(-16,-2),Vector2(-14,8),Vector2(-14,0),Vector2(-16,0),Vector2(-16,4),Vector2(-18,4),Vector2(-18,-2),Vector2(-18,0),Vector2(-20,-2)]:
		await place(c+Vector2(-3.38,0),-PI/2)
		var r: Dictionary=game.builder.target()
		if game.builder.check(r)=="":
			return r
		print("site rejected ",c,": ",game.builder.check(r))
	return {}

func ray(a: Vector3,b: Vector3) -> Dictionary:
	var q:=PhysicsRayQueryParameters3D.create(a,b,33)
	return game.get_world_3d().direct_space_state.intersect_ray(q)

func run() -> void:
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	game.handle_key(KEY_B)
	check(not game.builder.active and game.message.contains("workbench"),"building mode cannot bypass the bench")
	game.state.world().buildings.merge({"bench":true,"axe":true})
	game.state.add("wood",16)
	game.state.add("fiber",4)
	game.state.add("stone",5)
	check(game.avatar.knees.size()==2 and game.avatar.boots.size()==2,"player now has real knee and boot articulation")
	game.handle_key(KEY_B)
	check(game.builder.active,"normal B toggles the actual build mode")
	var start: Dictionary=game.state.snapshot()
	var deck:=await find_cell(0)
	check(not deck.is_empty(),"native terrain rays find usable deck support")
	if deck.is_empty():
		quit(1)
		return
	var id:=Data.key(deck.x,deck.z,deck.y)
	var o:=Data.origin(deck)
	var resource: int=game.state.count("wood")
	game.builder.tick(0.15)
	var ghost: Transform3D=game.builder.preview.transform
	check(game.builder.preview.visible and game.builder.hint()=="","legal ghost has an actionable preview")
	game.handle_key(KEY_E)
	check(Data.existing(game.state).has(id) and game.state.count("wood")==resource-2 and game.avatar.placement>0.0,"normal Interact builds exact module, pays once and triggers the action pose")
	check(ghost.is_equal_approx(game.builder.bodies[id].transform),"native collider and visible ghost use exactly the same pose")
	game.handle_key(KEY_E)
	check(game.state.count("wood")==resource-2 and Data.existing(game.state).size()==1,"repeated conflicting placement does not charge or duplicate")
	for i in range(4):
		await physics_frame
	var top := ray(o+Vector3.UP*1.9,o-Vector3.UP)
	check(top.has("collider") and top.collider.get_meta("construction_id","")==id,"deck blocks the actual downward query at the built location")
	var protected:=Vector3i(roundi(o.x),floori(o.y),roundi(o.z))
	check(game.state.carve(protected,false)==0 and game.state.carve(protected,true)==0,"terrain operations cannot undermine or bury the support")

	var neighbor := Data.entry("deck",int(deck.x)+1,int(deck.z),int(deck.y),0,id)
	var no_parent:Dictionary=neighbor.duplicate()
	no_parent.support="99:99:99"
	check(not Data.attach_record(game.state,no_parent),"orphan support record rejected without spending")
	var extended:=Data.attach_record(game.state,neighbor)
	check(extended and not Data.removable(Data.existing(game.state),id),"independent ledger support prevents removing the preceding piece")
	var ni:=Data.key(neighbor.x,neighbor.z,neighbor.y)
	check(not Data.recycle(game.state,id),"cannot recycle a live support")
	check(Data.recycle(game.state,ni),"dependent can be removed first")
	game.builder.refresh_window(true)
	var checkpoint := Checkpoint.new()
	checkpoint.folder="user://qa-v13-build-%d" % Time.get_ticks_usec()
	check(checkpoint.save_data(game.state),"native checkpoint writer accepts canonical construction")
	var saved := State.new()
	check(Checkpoint.new().revision==0 and checkpoint.load_data(saved) and Data.existing(saved).has(id),"native checkpoint read preserves layout and stable ID")
	var malformed:Dictionary=game.state.snapshot()
	malformed.worlds.overworld.construction[id].rot=7
	check(not saved.restore(malformed),"invalid orientation rejected without mutating active game")
	await place(Vector2(-115,-110),0.0)
	check(game.builder.bodies.is_empty() and Data.existing(game.state).has(id),"unloaded physical piece deallocates without dropping its saved record")
	await place(Vector2(o.x-2.65,o.z),-PI/2)
	check(game.builder.bodies.has(id) and game.builder.bodies.size()==1,"stream return rebuilds exactly one native collision body")
	var paid: int=game.state.count("wood")
	check(game.builder.reclaim(id).contains("recovered") and game.state.count("wood")==paid+1,"clear removal returns only the partial recoverable material")
	check(not game.builder.reclaim(id).contains("recovered") and game.state.count("wood")==paid+1,"reclaim cannot duplicate refunds")
	check(game.state.restore(start),"same-supply snapshot restored for the alternative layout")
	game.load_world()
	game.builder.toggle()
	var wall:=await find_cell(1)
	check(not wall.is_empty(),"same supplies support a wall at a legal site")
	if wall.is_empty():
		quit(1)
		return
	var old_angle: int=game.builder.orientation
	game.handle_key(KEY_R)
	check(game.builder.orientation==posmod(old_angle+1,4),"normal Rotate changes facing by a quarter-turn")
	game.handle_key(KEY_R)
	game.handle_key(KEY_E)
	var w:=Data.existing(game.state)
	var wo:=Data.origin(w.values()[0]) if not w.is_empty() else Vector3.ZERO
	for i in range(4):
		await physics_frame
	var horizontal:=ray(wo+Vector3(-1.8,1.0,0.0),wo+Vector3(1.8,1.0,0.0))
	check(not w.is_empty() and horizontal.has("collider") and horizontal.collider.has_meta("construction_id"),"alternate rotated wall blocks a line of sight the floor leaves open")
	check(game.state.count("wood")==13 and game.state.count("fiber")==3,"alternate structure charges its own real materials")
	var far_piece:=Data.entry("ramp",240,240,16,0)
	check(game.builder.check(far_piece).contains("far"),"out of reach rejected before inserting geometry")
	var placed_id:String=w.keys()[0] if not w.is_empty() else ""
	if not placed_id.is_empty():
		game.player.position=Data.origin(w[placed_id])+Vector3(0,0.15,0)
		game.player.force_update_transform()
		await physics_frame
		check(game.builder.reclaim(placed_id).contains("Move bodies"),"cannot reclaim through an overlapping player body")
	game.builder.orientation=0
	var ramp:=await find_cell(2)
	check(not ramp.is_empty(),"same world has a valid ramp footing")
	if not ramp.is_empty():
		var ramp_id:=Data.key(ramp.x,ramp.z,ramp.y)
		game.handle_key(KEY_E)
		for i in range(6):
			await physics_frame
		var h:=Data.origin(ramp)
		var low:=ray(h+Vector3(0,2,0.70),h+Vector3(0,-1,0.70))
		var high:=ray(h+Vector3(0,2,-0.70),h+Vector3(0,-1,-0.70))
		check(Data.existing(game.state).has(ramp_id) and not low.is_empty() and not high.is_empty() and high.collider.get_meta("construction_id","")==ramp_id and high.position.y-low.position.y>0.45,"ramp exposes real inclined collision instead of a flat invisible box")
		await place(Vector2(h.x,h.z+1.72),0.0)
		var original_y: float=game.player.position.y
		for i in range(50):
			await physics_frame
			game.step_traversal(Vector2(0,-1),false,false,false,1.0/60.0)
		check(game.player.position.z<h.z+0.5 and game.player.position.y>original_y+0.25,"normal traversal climbs the built ramp")
		print("ramp origin=",h," player=",game.player.position," initialY=",original_y)
	await place(Vector2(-21.38,-10),-PI/2)
	game.builder.select(1)
	game.builder.orientation=0
	game.builder.offset=0
	var screen: Dictionary=game.builder.target()
	var sheltered:=Vector3(-17.40,game.ground(-17.40,-10.21)+0.06,-10.21)
	var before: Vector2=game.field_survey.wind_force(sheltered,11.0,1.3)
	var reason:String=game.builder.check(screen)
	check(reason=="","a legal Wind Cut site accepts an actual screen wall: "+reason)
	if reason=="":
		game.handle_key(KEY_E)
		for i in range(6):
			await physics_frame
		var after: Vector2=game.field_survey.wind_force(sheltered,11.1,1.3)
		check(before.length()>1.5 and game.field_survey.screen_cover(sheltered) and after.length()<0.30,"real screen wall reduces a live Wind Cut gust without requiring the handline")
		print("wind scope before=",before.length()," after=",after.length())
	var sealed:=Data.entry("deck",0,0,roundi(game.ground(0,0)*4),0)
	check(not Data.attach_record(game.state,sealed),"placement cannot occupy shelter/passage footprint")
	print("WILDHAVEN MODULAR: %d checks, %d failures" % [total,failures])
	quit(1 if failures else 0)
