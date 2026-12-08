extends SceneTree
const Rules=preload("res://settlement/works_ledger.gd")
var g: Node3D
var out: String
var failures:=0
var labels: CanvasLayer
var status: Label
var shown:=[]
var route_result: Dictionary={}
func _initialize() -> void:
	call_deferred("run")
func frames(n:int) -> void:
	for i in range(n): await physics_frame
func check(ok:bool, title:String, detail:Variant=null) -> void:
	if not ok: failures+=1
	print("TARGET ",JSON.stringify({"pass":ok,"check":title,"detail":detail}))
func snap(id:String) -> void:
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	var err:=im.save_png(out+"/"+id+".png")
	check(err==OK,id+" native PNG",str(im.get_size()))
func action(id:String) -> Button:
	return g.shell.actions.get(id) as Button
func mouse_click(b:Button) -> void:
	var p:=b.get_global_rect().get_center()
	var motion:=InputEventMouseMotion.new()
	motion.position=p
	root.push_input(motion,true)
	await frames(4)
	var press:=InputEventMouseButton.new()
	press.position=p
	press.button_index=MOUSE_BUTTON_LEFT
	press.pressed=true
	root.push_input(press,true)
	await frames(4)
	var release:=press.duplicate() as InputEventMouseButton
	release.pressed=false
	root.push_input(release,true)
	await frames(12)
func place(xz:Vector2) -> void:
	g.player.position=Vector3(xz.x,g.ground(xz.x,xz.y)+0.08,xz.y)
	g.player.velocity=Vector3.ZERO
	g.player.force_update_transform()
	g.motion.reset()
	g.refresh_window()
func rect(r: Rect2) -> Array:
	return [r.position.x,r.position.y,r.size.x,r.size.y]
func xz(v:Vector3) -> Vector2:
	return Vector2(v.x,v.z)
func collider_record(k: KinematicCollision3D) -> Dictionary:
	var object:=k.get_collider() as CollisionObject3D
	var owner: Node = object.shape_owner_get_owner(object.shape_find_owner(k.get_collider_shape_index())) if is_instance_valid(object) else null
	var c:=owner as CollisionShape3D
	var geom: Variant=null
	if c and c.shape is CylinderShape3D: geom={"radius":c.shape.radius,"height":c.shape.height}
	if c and c.shape is BoxShape3D: geom={"size":str(c.shape.size)}
	return {"node":str(object.get_path()) if object else "none","shape":c.shape.get_class() if c else "none","size":geom,"shape_center":str(c.global_position) if c else "","contact":str(k.get_position()),"normal":str(k.get_normal()),"shape_index":k.get_collider_shape_index()}
func show_caption(line:String) -> void:
	if labels==null:
		labels=CanvasLayer.new()
		labels.layer=120
		root.add_child(labels)
		status=Label.new()
		status.position=Vector2(20,22)
		status.add_theme_color_override("font_color",Color.WHITE)
		status.add_theme_color_override("font_outline_color",Color.BLACK)
		status.add_theme_constant_override("outline_size",7)
		status.add_theme_font_size_override("font_size",21)
		labels.add_child(status)
	status.text=line
	labels.show()
func steer(angle:float) -> void:
	g.yaw.rotation.y=angle
func approach(id:String, start:Vector2, target:Vector2, n:int, overhead:=false, follow:=false, expect_contact:=true) -> void:
	place(start)
	var velocity:=(target-start).normalized()
	g.yaw.rotation.y=atan2(-velocity.x,-velocity.y)
	g.avatar.rotation.y=g.yaw.rotation.y
	g.pitch.rotation.x=-.29
	await frames(20)
	var from:Vector3=g.player.position
	var hit:Dictionary={}
	var hits:Dictionary={}
	var shapes:Dictionary={}
	var path:=PackedStringArray()
	Input.action_press("wild_forward")
	for i in range(n):
		await physics_frame
		if follow: velocity=(target-xz(g.player.position)).normalized()
		steer(atan2(-velocity.x,-velocity.y))
		for j in range(g.player.get_slide_collision_count()):
			var collision: KinematicCollision3D=g.player.get_slide_collision(j)
			var normal:=collision.get_normal()
			if normal.y>.76: continue
			var hit_row:=collider_record(collision)
			var name:String=hit_row.node
			if not hits.has(name): hits[name]={"count":0,"example":hit_row}
			hits[name].count+=1
			var object:=collision.get_collider() as CollisionObject3D
			if object:
				var idx:=collision.get_collider_shape_index()
				var owner:=object.shape_owner_get_owner(object.shape_find_owner(idx)) as CollisionShape3D
				if owner: shapes[name+str(idx)]=owner
			if hit.is_empty(): hit=hit_row
		if i%10==0: path.append(str(g.player.position))
		if xz(g.player.position).distance_to(target)<.10: break
	Input.action_release("wild_forward")
	var arrival: Vector3=g.player.position
	g.lock_input=true
	g.synchronize_prop_pause()
	var initial_camera:Camera3D=g.camera
	var cam:=Camera3D.new()
	if overhead:
		g.scene_world.add_child(cam)
		cam.global_position=arrival+Vector3(0,4.8,3.4)
		cam.look_at(arrival+Vector3.UP*.34)
		cam.current=true
	print("CONTACT ",JSON.stringify({"id":id,"from":str(from),"to":str(arrival),"target":str(target),"remaining":xz(arrival).distance_to(target),"hits":hits,"path":Array(path)}))
	route_result={"distance":xz(arrival).distance_to(target),"hits":hits}
	check((route_result.distance<=.12)==expect_contact,id+" expected route arrival",route_result.distance)
	await snap(id+"-plain")
	for node:CollisionShape3D in shapes.values():
		var vis:=MeshInstance3D.new()
		vis.mesh=node.shape.get_debug_mesh()
		var mat:=StandardMaterial3D.new()
		mat.no_depth_test=true
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color=Color(1.,1.,.18,.61) if "StumpSolid" in str(node.get_parent().name) else Color(1.,.28,.72,.49)
		vis.material_override=mat
		g.scene_world.add_child(vis)
		vis.global_transform=node.global_transform
		shown.append(vis)
	var capsule:=MeshInstance3D.new()
	capsule.mesh=g.body_collider.shape.get_debug_mesh()
	var player_mat:=StandardMaterial3D.new()
	player_mat.no_depth_test=true
	player_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	player_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	player_mat.albedo_color=Color(.29,1.,.87,.45)
	capsule.material_override=player_mat
	g.scene_world.add_child(capsule)
	capsule.global_transform=g.body_collider.global_transform
	shown.append(capsule)
	var bodies:=PackedStringArray()
	for entry: String in hits: bodies.append(entry.get_file())
	show_caption(id+" | contacts: "+(", ".join(bodies) if not bodies.is_empty() else "none")+"\nCyan: player capsule | pink/yellow: exact collision shapes\nTarget "+str(target)+" | final "+str(arrival.snapped(Vector3.ONE*.01)))
	await snap(id+"-collision")
	labels.hide()
	for vis:Node in shown: vis.queue_free()
	shown.clear()
	if overhead:
		initial_camera.current=true
		cam.queue_free()
	g.lock_input=false
	g.synchronize_prop_pause()

const Hud=preload("res://presentation/hud.gd")
const Solid=preload("res://physics/world_solids.gd")
func orient(to:Vector3) -> void:
	var d:Vector3=to-g.player.position
	steer(atan2(-d.x,-d.z))
	g.pitch.rotation.x=-.28
func crate_body() -> RigidBody3D:
	return g.loose_props.items["trail_crate"]
func choice_at(p:Vector2) -> Dictionary:
	place(p)
	orient(crate_body().global_position)
	await frames(12)
	orient(crate_body().global_position)
	await physics_frame
	var selected: Dictionary=g.interaction_choice(g.aimed_resource())
	var c: RigidBody3D=g.loose_props.push_candidate(g.player,-g.yaw.global_basis.z)
	print("PUSH CHOICE ",JSON.stringify({"player":str(g.player.position),"crate":str(crate_body().global_position),"candidate":c!=null,"choice":str(selected.get("kind",""))}))
	return {"choice":selected.get("kind",""),"candidate":c!=null}
func overlap_check(crate:RigidBody3D) -> Array:
	var collider: CollisionShape3D=crate.get_child(0)
	var nominal: BoxShape3D=collider.shape
	var shape:=BoxShape3D.new()
	shape.size=nominal.size-Vector3.ONE*.045
	var q:=PhysicsShapeQueryParameters3D.new()
	q.shape=shape
	q.transform=collider.global_transform
	q.collision_mask=1
	q.exclude=[crate.get_rid(),g.player.get_rid()]
	var out_names:=[]
	for h:Dictionary in g.get_world_3d().direct_space_state.intersect_shape(q,20):
		var it: Node=h.collider
		out_names.append(String(it.name))
	return out_names
func debug_view(mid:Vector3, offset:Vector3) -> Camera3D:
	var cam:=Camera3D.new()
	g.scene_world.add_child(cam)
	cam.global_position=mid+offset
	cam.look_at(mid)
	cam.current=true
	return cam
func trace_push(id:String, boundary:float=INF) -> void:
	var crate:=crate_body()
	var p:=crate.global_position
	var cam:=debug_view(p+Vector3.UP*.25,Vector3(2.1,2.85,3.2))
	await snap(id+"-before")
	var peak:=0.
	var samples:=[]
	var violations:=[]
	var toast:=""
	# Change only the test input, never the crate transform once the run begins.
	for i in range(124):
		await physics_frame
		orient(crate.global_position)
		if i in [0,24,48]:
			g.handle_key(KEY_E)
			toast=g.message
		var colliders:=overlap_check(crate)
		if not colliders.is_empty(): violations.append([i,colliders])
		peak=maxf(peak,crate.linear_velocity.length())
		if i%8==0: samples.append([i,str(crate.global_position),str(crate.linear_velocity)])
	var movement:=xz(p).distance_to(xz(crate.global_position))
	var data:={"from":str(p),"to":str(crate.global_position),"movement_m":movement,"peak_mps":peak,"deep_static_overlaps":violations,"samples":samples,"last_message":toast}
	print("PUSH ",JSON.stringify(data))
	check(movement>.06 and peak>.10,id+" player E imparts real motion",data)
	check(violations.is_empty() and crate.global_position.x<boundary,id+" no sampled static penetration (22.5mm inset each face)",violations)
	await snap(id+"-after")
	g.camera.current=true
	cam.queue_free()
func pose_props(saved:Dictionary) -> void:
	g.state.world().physics=saved.duplicate(true)
	g.load_world()
	g.resume_game()
	g.lock_input=false
	await frames(30)
func goal_dashboard(id:String, title:String) -> void:
	g.show_shell("works-ops")
	await frames(13)
	var e:=Rules.read(g.state)
	var keys:=["source","irrigation","flow","crop","produce","harvests"]
	var limits:=[16,5,8,6,12,1]
	var controls: Array=g.shell.works_summary_panel.get_child(0).get_children()
	var bars:=controls.filter(func(x:Node):return x is ProgressBar)
	var ok:=bars.size()==6
	var texts:=[]
	for i in range(bars.size()):
		var bar: ProgressBar=bars[i]
		var v:int=e.get(keys[i],0)
		var lab: Label=controls[bar.get_index()-1]
		var suffix:String=Rules.goal_label(v,limits[i]) if i in [2,5] else "%d / %d"%[v,limits[i]]
		ok=ok and lab.text.ends_with(suffix) and bar.value==mini(v,limits[i]) and bar.max_value==limits[i] and g.shell.scroller.get_global_rect().encloses(lab.get_global_rect())
		texts.append(lab.text)
	var next:Label=controls.back()
	var hud:Array=Hud.next_step(g.state,false,true,false)
	check(ok,id+" six visible labels and truthful capped bars",texts)
	var expected_hud: String = "Power the gateway" if title=="Raise the beacon" else title
	check(next.text.begins_with(title+" �") and hud[0]==expected_hud,id+" dynamic UI and HUD guidance",{"station":next.text,"hud":hud})
	check(root.get_visible_rect().encloses(g.shell.works_return.get_global_rect()) and g.shell.scroller.scroll_vertical==0,id+" fixed return visible")
	await snap(id)
func growth_status(id:String, goal:String) -> void:
	await frames(4)
	var e:=Rules.read(g.state)
	var view: Node3D=g.works_view
	var phase:int=6 if e.produce>0 else e.crop
	var s:Node3D=view.sprout
	var first:Node3D=s.get_child(0)
	var objective:Array=Hud.next_step(g.state,false,true,false)
	print("CROP ",JSON.stringify({"id":id,"tick":g.state.tick,"crop":e.crop,"produce":e.produce,"flow":e.flow,"harvests":e.harvests,"growth":first.scale.x,"stage":phase,"visible":s.visible,"objective":objective,"label":view.station_label.text}))
	check(view.crop_signature==phase and s.visible==(phase>0) and absf(first.scale.x-(.22+.78*phase/6.))<.002 and objective[0]==goal,id+" rendered growth and actual HUD agree")
	await snap(id)
func production() -> void:
	place(Vector2(-1.7,5.1))
	g.show_shell("works")
	await goal_dashboard("01-connect","Connect the field circuit")
	action("works-page").pressed.emit()
	for key:String in ["rotor","pump","bed"]: action("works-install-"+key).pressed.emit()
	await goal_dashboard("02-start","Commission the field circuit")
	action("works-enable").pressed.emit()
	await goal_dashboard("03-refill","Refill the intake")
	for i in range(4): action("works-water").pressed.emit()
	await goal_dashboard("04-plant","Plant the grow bed")
	action("works-seed").pressed.emit()
	await goal_dashboard("05-wait","Let the settlement work")
	var tick:int=g.state.tick
	await frames(64)
	check(g.state.tick==tick,"Operations modal does not advance live production",[tick,g.state.tick])
	await mouse_click(g.shell.works_return)
	check(not g.shell.visible,"single Mouse click exits Operations")
	var bed: Vector3=g.works_view.p_for("bed")
	var c:=debug_view(bed+Vector3.UP*.25,Vector3(1.3,1.6,2.0))
	await growth_status("06-bed-empty","Let the settlement work")
	var e:=Rules.read(g.state)
	for wanted:int in [1,3,5,6]:
		for x in range(1400):
			await physics_frame
			if (int(e.produce)>0 if wanted==6 else int(e.crop)>=wanted): break
		check(int(e.produce)>0 if wanted==6 else int(e.crop)==wanted,"live unaccelerated ticks reach crop stage "+str(wanted))
		await growth_status("07-bed-stage-"+str(wanted),"Harvest ready" if wanted==6 else "Let the settlement work")
	g.camera.current=true
	c.queue_free()
	await goal_dashboard("08-harvest-ready","Harvest ready")
	action("works-harvest").pressed.emit()
	await goal_dashboard("09-file-goal-met","File the foundation trial")
	g.state.world().buildings.erase("beacon")
	await goal_dashboard("10-beacon-required","Raise the beacon")
	g.state.world().buildings.beacon=true
	await mouse_click(g.shell.works_return)
	place(Vector2(18.0,9.35))
	g.camera.look_at(g.player.position+Vector3.UP*12)
	g.handle_key(KEY_E)
	await frames(14)
	check(g.shell.current=="foundation-finale" and e.filed and g.shell.finale_values.get("flow",-1)==e.flow,"authored arch interaction files a qualified trial",g.shell.finale_values)
	await snap("11-trial-complete")

func aim_play(target:Vector3) -> bool:
	orient(target)
	var view_center: Vector2=root.get_visible_rect().size*.5
	for j in range(33):
		await physics_frame
		var err:Vector2=g.camera.unproject_position(target)-view_center
		if err.length()<13.: return true
		g.yaw.rotate_y(-clampf(err.x,-110,110)*.0027)
		g.pitch.rotation.x=clampf(g.pitch.rotation.x-clampf(err.y,-100,100)*.0027,-1.10,.38)
	return false
func input_action(which:String) -> void:
	var down:InputEvent
	if which=="E":
		var e:=InputEventKey.new()
		e.physical_keycode=KEY_E
		e.keycode=KEY_E
		e.pressed=true
		down=e
	elif which=="right-click":
		var e:=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_RIGHT
		e.position=root.get_visible_rect().size*.5
		e.global_position=e.position
		e.pressed=true
		down=e
	else:
		var e:=InputEventJoypadButton.new()
		e.button_index=JOY_BUTTON_X
		e.device=0
		e.pressed=true
		down=e
	root.push_input(down,true)
	await frames(2)
	var up:InputEvent=down.duplicate()
	up.pressed=false
	root.push_input(up,true)
func old_fixture(p:Dictionary, at:Vector2) -> void:
	await pose_props(p)
	# Test setup resets transient action state only, never a production save.
	g.loose_props.push_mode=""
	g.loose_props.jammed=false
	place(at)
	await frames(21)
func input_probe(which:String, p:Dictionary) -> void:
	await old_fixture(p,Vector2(2.495,2.093))
	var box:=crate_body()
	var wanted:Vector3=box.global_position
	var delta:Vector3=wanted-g.player.global_position
	g.shoulder_sign=1.
	g.yaw.rotation.y=atan2(-delta.x,-delta.z)+.78
	g.pitch.rotation.x=-1.10
	await frames(12)
	var ray_dir:Vector3=g.camera.project_ray_normal(root.get_visible_rect().size*.5)
	var ray:=PhysicsRayQueryParameters3D.create(g.camera.global_position,g.camera.global_position+ray_dir*9.,37,[g.player.get_rid()])
	var hit:=g.get_world_3d().direct_space_state.intersect_ray(ray)
	check(hit.get("collider")==box,which+" center ray hits real crate shape",str(hit.get("collider")))
	var selected:Dictionary=g.interaction_choice(g.aimed_resource())
	var err:float=(g.camera.unproject_position(wanted)-root.get_visible_rect().size*.5).length()
	var physical:bool=g.loose_props.push_candidate(g.player,-g.yaw.global_basis.z)!=null
	var data:Dictionary={"choice":selected,"reticle_px":err,"candidate":physical,"player":str(g.player.position),"crate":str(wanted)}
	check(selected.get("kind","")=="push-crate" and selected.get("text","")=="Push the crate clear",which+" old pose resolves precise crate",data)
	await snap("legacy-"+which+"-aim")
	var at:Vector3=box.global_position
	var peak:=0.
	var overlaps:=[]
	await input_action(which)
	for j in range(45):
		await physics_frame
		peak=maxf(peak,box.linear_velocity.length())
		var o:=overlap_check(box)
		if not o.is_empty(): overlaps.append(o)
	var first_travel:=xz(box.global_position).distance_to(xz(at))
	if first_travel<.06:
		check(g.message.contains("wedged") and g.loose_props.jammed,which+" blocked push truthfully reports the jam",{"travel":first_travel,"message":g.message})
		await aim_play(box.global_position)
		var lift_choice:Dictionary=g.interaction_choice(g.aimed_resource())
		check(lift_choice.get("kind")=="push-crate" and str(lift_choice.get("text")).contains("Lift"),which+" deliberate lift action available",lift_choice)
		await input_action(which)
		for j in range(570):
			await physics_frame
			peak=maxf(peak,box.linear_velocity.length())
			var o:=overlap_check(box)
			if not o.is_empty():overlaps.append(o)
			if g.loose_props.push_mode.is_empty() and j>60:break
	var travel:=xz(box.global_position).distance_to(xz(at))
	check(travel>.35 and not g.loose_props.jammed and not g.shell.visible and overlaps.is_empty(),which+" actual recovery moves the unchanged solid crate, not a false receipt",{"peak":peak,"travel":travel,"overlap":overlaps,"message":g.message})
	if which=="E":
		await snap("legacy-E-after")
		if not g.shell.visible:
			await approach("legacy-E-then-walk",Vector2(2.49,2.65),Vector2(2.5,1.8),115,true,true,true)
	if g.shell.visible:g.resume_game()
func exclusions(p:Dictionary) -> void:
	await old_fixture(p,Vector2(2.495,2.093))
	var body:=crate_body()
	var garden_p:Vector3=Vector3(2.,g.ground(2.,1.)+.27,1.)
	await aim_play(garden_p)
	var selected:Dictionary=g.interaction_choice(g.aimed_resource())
	var screen_error:float=(g.camera.unproject_position(body.global_position)-root.get_visible_rect().size*.5).length()
	check(selected.get("kind","")=="garden","Garden aiming retains garden even with nearby crate",{"choice":selected,"crate_error_px":screen_error})
	await input_action("E")
	check(g.shell.visible and g.shell.current=="camp-garden","E on garden opens correct UI")
	await snap("garden-aim-keeps-garden")
	await old_fixture(p,Vector2(2.495,2.093))
	var point:Vector3=crate_body().global_position
	var behind:=Solid.body(g.scene_world,"QA_CrateSightBlock")
	var a:Vector3=(g.player.global_position+Vector3.UP*.38+point)*.5
	Solid.box(behind,a,Vector3(.63,1.02,.10))
	await aim_play(point)
	var wall:Dictionary=g.interaction_choice(g.aimed_resource())
	check(wall.get("kind","")!="push-crate" and not g.aimed_push_crate(),"solid occlusion denies precise crate priority",wall)
	behind.queue_free()
	await old_fixture(p,Vector2(4.42,-.50))
	var rid:int=6
	var target:Vector3=g.resource_contact(rid)
	await aim_play(target)
	var got:int=g.aimed_resource()
	var good:Dictionary=g.interaction_choice(got)
	check(got==rid and good.get("kind","")=="resource","reachable aimed fiber retains priority",{"aimed":got,"choice":good})
	await snap("aimed-resource-remains-available")
func preserve_pose(p:Dictionary) -> void:
	await old_fixture(p,Vector2(2.495,2.093))
	var runtime:Array=g.loose_props.observe()["trail_crate"]
	var saved:Array=p.trail_crate
	var err:=Vector3(runtime[0]-saved[0],runtime[1]-saved[1],runtime[2]-saved[2]).length()
	check(err<.055,"legacy checkpoint crate restores location rather than new default",{"error_m":err,"runtime":runtime})
func run() -> void:
	out=OS.get_environment("DOT_QA_OUTPUT")
	if out.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	root.size=Vector2i(1280,720)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.lock_input=true
	g.set_process_input(true)
	g.set_process_unhandled_input(true)
	g.state.start(8063)
	g.start_intro()
	await frames(8)
	g.player.position=Vector3(-2.4,-15.0,-1.7)
	g.handle_key(KEY_E)
	g.player.position=Vector3(2.65,-15.0,-2.4)
	g.handle_key(KEY_E)
	await frames(70)
	check(not g.inside_shelter and g.state.seed_value==8063,"isolated seed 8063")
	g.state.world().buildings.merge({"axe":true,"bench":true,"lens":true,"kiln":true,"beacon":true,"camp":true},true)
	g.state.knowledge.optics_tested=true
	g.state.knowledge.quartz_observed=true
	for item:String in ["wood","stone","fiber","ceramic","water","berries"]: g.state.add(item,12)
	g.build_markers()
	g.resume_game()
	g.lock_input=false
	g.synchronize_prop_pause()
	g.hud.hide()



	var input:=FileAccess.open(OS.get_environment("DOT_QA_PROP_POSES"),FileAccess.READ)
	var poses:Dictionary=JSON.parse_string(input.get_as_text())
	await preserve_pose(poses)
	for which:String in ["E","right-click","pad-X"]:
		await input_probe(which,poses)
	await exclusions(poses)
	print("TARGET SUMMARY ",failures)
	quit(1 if failures else 0)

