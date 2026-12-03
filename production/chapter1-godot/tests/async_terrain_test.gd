extends SceneTree
const SITE:=Vector2i(16,31)
var game: Node3D
var failed:=0
var checks:=0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,detail: String) -> void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL async terrain: ",detail)

func pose(p: Vector3) -> void:
	game.player.position=p
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.refresh_window()

func wait_job() -> void:
	for i in range(650):
		if game.terrain_job==null:
			return
		await process_frame

func wait_staged() -> void:
	for i in range(650):
		if not game.staged_chunks.is_empty() or game.terrain_job==null:
			return
		await process_frame

func ground_hit() -> Dictionary:
	var space:=game.get_world_3d().direct_space_state
	var q:=PhysicsRayQueryParameters3D.create(Vector3(16.12,17,31.12),Vector3(16.12,-7,31.12),32)
	return space.intersect_ray(q)

func run() -> void:
	if not "--qa-fresh" in OS.get_cmdline_user_args() or not "--qa-campaign" in OS.get_cmdline_user_args():
		quit(2)
		return
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.shell.actions["new"].pressed.emit()
	game.screen_story.finish()
	game.lock_input=true
	var y:=roundi(game.ground(16,31))
	var at:=Vector3i(SITE.x,y,SITE.y)
	pose(Vector3(16,y,34.5))
	game.avatar.rotation.y=0
	game.state.world().buildings.axe=true
	for i in range(35):
		await physics_frame
	check(game.chunks.size()==25,"start with real resident terrain")
	var intact:=ground_hit()
	check(not intact.is_empty(),"intact ground intersects native ray")
	game.handle_key(KEY_X)
	check(game.terrain_job!=null,"actual X input route queued a corner edit")
	check(game.state.world().volume.is_empty() and game.state.count("stone")==0,"pending edit changed neither geometry state nor inventory")
	check(not game.request_terrain_edit(at,false),"second brush cannot replace pending operation")
	game.show_shell("pause")
	for i in range(50):
		await process_frame
	check(game.terrain_job!=null and game.state.world().volume.is_empty(),"pause keeps old terrain")
	check(not game.request_save(),"pending edit is not included in checkpoint")
	game.resume_game()
	await wait_staged()
	check(not game.staged_chunks.is_empty() and game.staged_chunks.values().all(func(n: Node): return not n.is_inside_tree()),"staged geometry and colliders remain off-tree")
	var while_staged:=ground_hit()
	check(not while_staged.is_empty() and is_equal_approx(while_staged.position.y,intact.position.y) and game.state.count("stone")==0,"mid-stage native collision and inventory still match old terrain")
	await wait_job()
	check(game.staged_chunks.is_empty(),"no staged nodes after commit")
	check(game.terrain_job==null and not game.state.world().volume.is_empty() and game.state.count("stone")>0,"resume commits exactly one brush")
	await physics_frame
	await physics_frame
	var dug:=ground_hit()
	check(not dug.is_empty() and not intact.is_empty() and dug.position.y<intact.position.y-0.55,"native ground collider changed with visible cut")
	var edits: Dictionary=game.state.world().volume.duplicate()
	var stone: int=game.state.count("stone")
	check(game.request_terrain_edit(at,true) and game.terrain_job!=null,"clear backfill queued")
	game.show_shell("pause")
	pose(Vector3(at))
	await physics_frame
	await physics_frame
	check(not game.can_backfill(at),"late arriving player occupies queued fill brush")
	game.resume_game()
	await wait_job()
	check(game.terrain_job==null and game.state.world().volume==edits and game.state.count("stone")==stone,"late collision cancels fill without spending material")
	pose(Vector3(16,y,34.5))
	await physics_frame
	await physics_frame
	check(game.request_terrain_edit(at,true) and game.terrain_job!=null,"retry queues with player clear")
	await wait_staged()
	check(not game.staged_chunks.is_empty(),"new expedition test interrupts already created stage")
	var orphan_ref: WeakRef=weakref(game.staged_chunks.values()[0])
	game.start_new_expedition()
	game.screen_story.finish()
	await wait_job()
	check(orphan_ref.get_ref()==null and game.staged_chunks.is_empty(),"world epoch frees detached chunks on discard")
	check(game.terrain_job==null and game.state.world().volume.is_empty() and game.state.count("stone")==0,"new expedition cannot receive stale geometry or previous inventory")
	pose(Vector3(16,y,34.5))
	for i in range(35):
		await physics_frame
	var reset:=ground_hit()
	check(not reset.is_empty() and not intact.is_empty() and is_equal_approx(reset.position.y,intact.position.y),"new expedition keeps original ground collision")
	print("WILDHAVEN ASYNC TERRAIN: %d checks, %d failures" % [checks,failed])
	quit(1 if failed else 0)
