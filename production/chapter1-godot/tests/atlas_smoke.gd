extends SceneTree
# Native supplementary gate; run on isolated project with --qa-fresh --qa-campaign --qa-atlas.
var game:Node3D
var failures:=0
func _initialize()->void:
	call_deferred("run")
func wait_frames(n:int)->void:
	for i in range(n):await process_frame
func check(ok:bool,label:String)->void:
	if not ok:failures+=1
	print("ATLAS_CHECK ",JSON.stringify({"pass":ok,"label":label}))
func key(k:int)->void:
	var e:=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=true
	root.push_input(e,true)
	e=e.duplicate()
	e.pressed=false
	root.push_input(e,true)
func run()->void:
	root.size=Vector2i(1280,720)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	await wait_frames(12)
	# Explicit fixture for navigation only; not the release checkpoint gate.
	game.state.start(8063)
	game.state.intro_complete=true
	game.inside_shelter=false
	game.load_world()
	game.resume_game()
	game.lock_input=false
	await wait_frames(60)
	var a:Control=game.atlas
	check(a.map_tex!=null and a.route_ready,"real seed tile and route graph built")
	check(a.seen.size()>0,"discovery records earned while playing")
	var r:=Rect2(10,20,700,500)
	var c:=Vector2(25,-30)
	var p:=Vector2(36,-18)
	check(a.screen_to_world(a.world_to_screen(p,r,c,4.,0.),r,c,4.,0.).distance_to(p)<.001,"world/map coordinates round-trip")
	key(KEY_TAB)
	await wait_frames(6)
	check(a.full and game.shell.visible,"Tab opens full map and pauses expedition")
	var old_tick:int=game.state.tick
	var old_pos:Vector3=game.player.position
	await create_timer(.25).timeout
	check(game.state.tick==old_tick and game.player.position.distance_to(old_pos)<.001,"atlas pauses earned time and movement")
	a.set_waypoint(Vector2(12,8))
	await wait_frames(20)
	check(a.has_waypoint and game.state.world().atlas_waypoint==[12.,8.],"waypoint stored in expedition state")
	var snapshot:Dictionary=game.state.snapshot()
	var fresh:RefCounted=game.State.new()
	check(fresh.restore(snapshot) and fresh.world().atlas_waypoint==[12.,8.],"waypoint survives state round-trip")
	if DisplayServer.get_name()!="headless":
		var out:=OS.get_environment("DOT_QA_OUTPUT")
		if not out.is_empty():
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png(out+"/atlas-full.png")==OK,"full map native screenshot")
	key(KEY_ESCAPE)
	await wait_frames(6)
	check(not a.full and not game.shell.visible,"Escape returns directly to play")
	if DisplayServer.get_name()!="headless":
		var out:=OS.get_environment("DOT_QA_OUTPUT")
		if not out.is_empty():
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png(out+"/atlas-mini.png")==OK,"minimap native screenshot")
	a.clear_waypoint()
	check(not a.has_waypoint and not game.state.world().has("atlas_waypoint"),"clear waypoint removes persisted target")
	print("ATLAS_SUMMARY ",failures)
	quit(1 if failures else 0)
