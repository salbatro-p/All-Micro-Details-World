extends SceneTree

var game: Node3D
var checks:=0
var failures:=0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, note: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",note)

func ticks(n: int) -> void:
	for i in n:
		await physics_frame

func key(code: Key, down: bool = true) -> void:
	var event:=InputEventKey.new()
	event.physical_keycode=code
	event.pressed=down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func mouse(index: MouseButton, down: bool) -> void:
	var event:=InputEventMouseButton.new()
	event.button_index=index
	event.pressed=down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func photo(name: String) -> void:
	if DisplayServer.get_name()=="headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	frame.resize(800,450,Image.INTERPOLATE_LANCZOS)
	check(frame.save_jpg("res://build/"+name+".jpg",.86)==OK,"save "+name)

func run() -> void:
	if not "--qa-fresh" in OS.get_cmdline_user_args() or not "--qa-campaign" in OS.get_cmdline_user_args():
		quit(2)
		return
	if DisplayServer.get_name()!="headless":
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.shell.actions["controls"].pressed.emit()
	await ticks(12)
	check(game.shell.current=="controls" and game.shell.body.get_child(0).get_child_count()==2,"title has two controls columns")
	await photo("clear-controls-reference")
	game.shell.actions["back"].pressed.emit()
	game.shell.actions["new"].pressed.emit()
	game.screen_story.finish()
	await ticks(40)
	key(KEY_F1)
	key(KEY_F1,false)
	await ticks(3)
	check(game.shell.visible and game.shell.current=="controls","F1 opens controls from campaign")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE,false)
	await ticks(3)
	check(game.shell.current=="pause","the guide returns to Pause")
	game.shell.actions["toggle-guidance"].pressed.emit()
	check(not game.prefs.values.exploration_hints,"pause button disables guidance")
	game.shell.actions["resume"].pressed.emit()
	await ticks(4)
	check(not game.hud.objective.visible and game.hud.bearing.text.is_empty(),"no automatic mission or bearing")
	var from:Vector3=game.player.position
	key(KEY_W)
	await ticks(25)
	key(KEY_W,false)
	check(from.distance_to(game.player.position)>.35,"WASD input still moves player with suggestions disabled")
	var wood: Vector3=game.resource_foot(11)
	# Aim at the real mesh from a calibrated close approach, then send an actual mouse event.
	game.player.position=wood+Vector3(0,.18,1.0)
	game.player.force_update_transform()
	game.yaw.rotation.y=0
	game.pitch.rotation.x=-.2
	await ticks(8)
	game.camera.look_at(game.resource_contact(11))
	game._refresh_ui()
	check(game.aimed_resource()==11 and game.hud.action_label.text.begins_with("LMB / E") and game.hud.action_label.text.contains("driftwood"),"aimed loose wood shows current mouse/use controls and resource")
	await photo("clear-controls-gather")
	mouse(MOUSE_BUTTON_LEFT,true)
	await ticks(4)
	mouse(MOUSE_BUTTON_LEFT,false)
	check(game.state.count("wood")>0,"left click gathers aimed wood without a mission")
	var reeds: Vector3=game.resource_foot(12)
	game.player.position=reeds+Vector3(0,.08,.65)
	game.player.force_update_transform()
	await ticks(8)
	var i:int=game.near_resource()
	check(i>=0 and game.fieldcraft.kind(i)=="","a loose resource is nearby for use")
	var before:String=JSON.stringify(game.state.world().removed)
	mouse(MOUSE_BUTTON_RIGHT,true)
	await ticks(3)
	mouse(MOUSE_BUTTON_RIGHT,false)
	check(before!=JSON.stringify(game.state.world().removed),"right click invokes the existing nearby interaction")
	key(KEY_I)
	key(KEY_I,false)
	await ticks(3)
	check(game.shell.current=="kit" and game.shell.visible,"Field Kit remains available without objective completion")
	key(KEY_I)
	key(KEY_I,false)
	await ticks(3)
	check(not game.shell.visible,"pressing I again closes Field Kit from a focused menu")
	check(game.state.world().buildings.is_empty(),"no mandatory task granted progress")
	key(KEY_3)
	key(KEY_3,false)
	await ticks(3)
	check(game.state.world().buildings.has("bench"),"can craft the workbench directly with gathered materials")
	key(KEY_B)
	key(KEY_B,false)
	await ticks(3)
	check(game.builder.active and game.hud.build_line.visible and game.hud.objective.text=="Field construction","construction mode and its contextual hints remain available")
	var palette = game.hud.build_palette
	check(palette.visible and palette.cards.size()==3 and palette.selected_kind=="deck","illustrated catalog shows the three existing build pieces")
	var bag: Dictionary = game.state.bag.duplicate(true)
	var modules: int = game.state.world().get("construction",{}).size()
	key(KEY_2)
	key(KEY_2,false)
	await ticks(6)
	check(palette.selected_kind=="wall" and game.builder.selected==1,"keyboard selection and visual card agree")
	check(palette.stock["wall:wood"].text=="%d/3"%game.state.count("wood"),"wall cost reads actual ledger and stock")
	check(game.state.bag==bag and game.state.world().get("construction",{}).size()==modules,"catalog selection never spends or places")
	key(KEY_B)
	key(KEY_B,false)
	await ticks(3)
	check(not palette.visible and not game.builder.active,"leaving build mode hides the catalog")
	print("WILDHAVEN CLEAR CONTROLS: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)

