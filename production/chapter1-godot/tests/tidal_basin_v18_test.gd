extends SceneTree
const Rules=preload("res://basin/water_ledger.gd")
const DT:=1.0/60.0
var game: Node3D
var checks:=0
var failures:=0
var render:=false

func _initialize() -> void:
	call_deferred("run")

func ok(value: bool,name: String) -> void:
	checks+=1
	if not value:
		failures+=1
		printerr("FAIL ",name)

func settle(n: int) -> void:
	for i in range(n):
		await physics_frame

func restart() -> void:
	if is_instance_valid(game):
		root.remove_child(game)
		game.queue_free()
	game=preload("res://basin/tidal_basin.tscn").instantiate()
	root.add_child(game)
	game.lock=true
	await settle(7)

func tick_to(t: int) -> void:
	while game.book.s.clock<t:
		game.book.advance()
	game.tick_visual(float(game.book.s.clock),DT)

func route(points: Array[Vector2]) -> bool:
	for p in points:
		var arrived:=false
		for i in range(430):
			await physics_frame
			var here:=Vector2(game.player.position.x,game.player.position.z)
			var delta:=p-here
			if delta.length()<.34:
				arrived=true
				break
			var wet: float=game.depth_at(game.player.position,game.water.position.y)
			game.move.simulate(game.player,delta.normalized()*minf(1.0,delta.length()*2.5),false,false,DT,lerpf(1.,.48,clampf(wet/.20,0.,1.)))
		if not arrived:
			printerr("Route stuck at ",game.player.position," approaching ",p)
			return false
	return true

func use(which: String) -> void:
	ok(game.near_action()==which,"native near interaction selects "+which+" observed "+game.near_action())
	game.handle(KEY_E)
	await settle(4)

func shot(id: String,direction: float) -> void:
	if not render:
		return
	game.yaw.rotation.y=direction
	game.pitch.rotation.x=-.36
	game.avatar.rotation.y=direction
	await settle(25)
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	frame.resize(1160,653,Image.INTERPOLATE_LANCZOS)
	ok(frame.save_jpg("res://build/"+id+".jpg",.91)==OK,"actual GPU image "+id)

func run() -> void:
	var law:=Rules.new()
	ok(law.act("cut0").contains("removed") and law.act("cut2").contains("notches"),"unconnected gravity path cannot start water")
	law.act("cut1")
	law.act("cut2")
	for i in range(15):
		law.advance()
	ok(law.s.leak>0,"high inlet causes real spillage before lining")
	var spill: int=law.s.leak
	ok(law.act("seal").contains("lined") and law.s.recoveries==1,"repair accounts for a previously observed leak")
	for i in range(30):
		law.advance()
	ok(law.s.leak==spill and law.s.spent==Rules.TARGET,"liner stops later loss and orchard finishes")
	var validated:=Rules.new()
	ok(validated.restore(JSON.parse_string(JSON.stringify(law.snapshot()))),"JSON accepts valid mass, spend and route")
	var invalid:=law.snapshot()
	invalid.tank+=1
	ok(not validated.restore(invalid),"restore rejects free water")
	invalid=law.snapshot()
	invalid.wood+=1
	ok(not validated.restore(invalid),"restore rejects unmatched material spend")
	ok(law.act("overlook").contains("Come back") and not law.s.scouted,"walkable overlook does not skip provisions")
	var bucket:=Rules.new()
	for i in range(5):
		bucket.act("source")
		bucket.act("tank")
		for n in range(5):
			bucket.advance()
	ok(bucket.s.mode=="manual" and bucket.s.spent==Rules.TARGET and bucket.s.wood==8,"five manual carry loads grow the same crop without spending construction stock")
	render=DisplayServer.get_name()!="headless" and "--gpu-basin" in OS.get_cmdline_user_args()
	if render:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
		root.size=Vector2i(1280,720)
	await restart()
	ok(game.book.snapshot()==Rules.DEFAULT and game.plug_bodies[1].collision_layer==1 and game.bridge_body.collision_layer==0,"common start; west obstruction is physical and east pump span does not yet exist")
	await shot("v18-basin-opening",.0)
	ok(await route([Vector2(10.30,3.0),Vector2(10.3,-3.1),Vector2(-5.0,-4.6)]),"start to the upstream plug using the existing bank trail")
	await use("cut0")
	ok(await route([Vector2(-5,-1.45)]),"west approach at low tide")
	await use("cut1")
	ok(game.plug_bodies[1].collision_layer==0 and not game.plugs[1].visible,"first crossing choice visibly removes a physical obstruction")
	ok(await route([Vector2(-5.02,1.2),Vector2(-5.0,2.21)]),"native capsule crosses the newly opened low ford")
	await use("cut2")
	ok(game.book.s.mode=="gravity" and game.book.s.wood==8,"gravity connected using no paid material yet")
	tick_to(14)
	var loss: int=game.book.s.leak
	ok(loss>0 and game.leak.visible and not game.waterline.visible,"high water visibly spills before repair")
	var ford:=Vector3(-5,-.23,0)
	ok(game.depth_at(ford,game.water.position.y)>.16,"same rendered tide puts the low route in wading water")
	await shot("v18-gravity-high-tide",-2.85)
	ok(await route([Vector2(-6.40,2.63)]),"repair lip is physically reachable from the orchard side")
	await use("seal")
	tick_to(16)
	ok(game.book.s.leak==loss and game.book.s.recoveries==1 and game.liner.visible and game.waterline.visible,"repair retains both material cost and corrected visible flow")
	tick_to(45)
	ok(await route([Vector2(-.45,6.85)]),"native walk reaches the watered orchard")
	await use("harvest")
	ok(game.book.s.harvest and game.orchard.visible,"fruit is earned by water reaching the roots")
	ok(await route([Vector2(-5,2.45),Vector2(-5,-2.48),Vector2(.15,-14.5)]),"gravity opening changes the native route to the final overlook")
	await use("overlook")
	ok(game.book.s.scouted,"route closes only after carrying grown provisions beyond the inlet")
	var grav: Dictionary=game.book.snapshot()
	
	await restart()
	ok(game.book.snapshot()==Rules.DEFAULT,"pump starts from exact same water and construction stock")
	ok(await route([Vector2(10.30,3.0),Vector2(10.3,-3.1),Vector2(5.0,-4.05)]),"pump intake is physically reachable even before installing shortcut")
	await use("pump0")
	ok(await route([Vector2(10.3,-2.6),Vector2(10.3,2.6),Vector2(5,2.72)]),"established dry path reaches opposite span anchor")
	await use("pump1")
	ok(game.bridges.visible and game.bridge_body.collision_layer==1,"pump option constructs a real elevated route")
	ok(await route([Vector2(5,5.25)]),"pump outlet approached by actual movement")
	await use("pump2")
	tick_to(13)
	ok(game.book.s.mode=="pump" and game.book.s.leak==0 and game.pipe.visible,"high route has a connected delivery pipe and no west leak")
	ok(game.depth_at(Vector3(5,.201,0),game.water.position.y)==0.0,"built bypass remains dry at highest tide")
	await shot("v18-pump-high-tide",.10)
	tick_to(41)
	ok(await route([Vector2(-.45,6.85)]),"pump route reaches its grown orchard")
	await use("harvest")
	ok(await route([Vector2(5,2.55),Vector2(5,-2.64),Vector2(.15,-14.5)]),"native capsule crosses the actual pump span")
	await use("overlook")
	var pumped: Dictionary=game.book.snapshot()
	ok(pumped.scouted and pumped.wood<grav.wood and pumped.stone<grav.stone and pumped.leak<grav.leak,"same starting stock yields different physical builds, cost and loss")
	var readback:=Rules.new()
	ok(readback.restore(JSON.parse_string(JSON.stringify(pumped))) and readback.s==pumped,"pump roundtrip retains the earned outcome")
	var files:=preload("res://basin/pilot_save.gd").new()
	files.stem="user://qa-tidal-basin-%d"%Time.get_ticks_usec()
	ok(readback.restore(grav) and files.write(readback),"writes the first isolated route checkpoint")
	ok(readback.restore(pumped) and files.write(readback) and files.latest().world==pumped,"newest independent slot reopens the pump outcome")
	var latest:=files.latest()
	var f:=FileAccess.open("%s-%d.json"%[files.stem,latest.slot],FileAccess.WRITE)
	f.store_string("broken checkpoint")
	f.close()
	ok(files.latest().world==grav,"damaged newest slot falls back to intact gravity result")
	print("TIDAL BASIN gravity=",grav," pump=",pumped)
	print("WILDHAVEN TIDAL BASIN: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
