extends SceneTree
const Chart=preload("res://expedition/relay_field_chart.gd")
const Relay=preload("res://campaign/stone_relay.gd")
const Survey=preload("res://expedition/wind_survey.gd")
const Ledger=preload("res://expedition/survey_ledger.gd")
const DT:=1.0/60.0
var game: Node3D
var checks:=0
var failed:=0
var capture:=false

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,detail: String) -> void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL chart: ",detail)

func click(id: String) -> bool:
	var b: Button=game.shell.actions.get(id)
	if not is_instance_valid(b) or b.disabled:
		return false
	b.pressed.emit()
	return true

func ticks(n: int) -> void:
	for i in range(n):
		await physics_frame

func walk(points: Array[Vector2]) -> bool:
	for goal in points:
		var reached:=false
		for i in range(410):
			await physics_frame
			var here:=Vector2(game.player.position.x,game.player.position.z)
			var dist:=goal-here
			if dist.length()<.21:
				reached=true
				break
			game.step_traversal(dist.normalized()*minf(1.0,dist.length()*4.0),false,false,false,DT)
			game.refresh_window()
		if not reached:
			printerr("Chart walk stalled: ",game.player.position," -> ",goal)
			return false
	return true

func photo(name: String) -> void:
	if capture:
		game._refresh_ui()
		await ticks(12)
		await RenderingServer.frame_post_draw
		var frame:=root.get_texture().get_image()
		frame.resize(800,450,Image.INTERPOLATE_LANCZOS)
		check(frame.save_jpg("res://build/"+name+".jpg",.83)==OK,"rendered "+name)

func run() -> void:
	if not "--qa-fresh" in OS.get_cmdline_user_args() or not "--qa-campaign" in OS.get_cmdline_user_args():
		quit(2)
		return
	capture=DisplayServer.get_name()!="headless"
	if capture:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.shell.actions["new"].pressed.emit()
	game.screen_story.finish()
	game.lock_input=true
	await ticks(35)
	game.handle_key(KEY_I)
	check(not game.shell.actions.has("relay-chart") and not Chart.known(game.state),"fresh Field Kit does not reveal unearned route notes")
	game.resume_game()
	var entrance:=Vector2(16.30,Relay.SIDE_END.y)
	game.player.position=Vector3(entrance.x,game.ground(entrance.x,entrance.y)+.12,entrance.y)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	await ticks(8)
	check(await walk([Relay.LANDING]),"native walk from the free eastern entrance to the cache")
	game.handle_key(KEY_E)
	check(Chart.known(game.state) and game.state.count("wood")==4 and game.message.contains("field chart"),"actual salvage grants supplies and discoverable notes")
	game.handle_key(KEY_I)
	check(click("relay-chart") and game.shell.current=="relay-chart","Field Kit opens the chart")
	check(game.shell.actions.has("relay-ridge") and game.shell.actions.has("relay-wind") and game.shell.badge.text.contains("2 wood + 1 fiber"),"both proposals and actual handline price appear")
	await photo("relay-field-chart")
	check(click("relay-ridge") and game.relay_course=="ridge" and game.hud.bearing.text.contains("Wind Survey station"),"free ridge can be pinned independently")
	game.handle_key(KEY_I)
	check(click("relay-chart"),"chart can be reopened to change the proposed route")
	check(click("relay-wind") and not game.shell.visible and game.relay_course=="wind" and game.hud.bearing.text.contains("Wind Survey station"),"chosen objective appears on normal compass")
	var record:=Ledger.record(game.state)
	check(not record.started and str(record.route).is_empty() and game.state.count("water")==0,"pin grants no survey outcomes")
	var approach: Array[Vector2]=[Vector2(10,-6),Vector2(10,-3.8),Vector2(7,-2.08),Vector2(4,-1)]
	check(await walk(approach),"can leave the relay and reach reeds")
	game.handle_key(KEY_E)
	check(game.state.count("fiber")>=1,"gather the missing fiber through actual interaction")
	check(await walk([Vector2(2,-7.5),Vector2(-6,-7.5),Vector2(-8.4,-6.7),Survey.STATION]),"connected native walk reaches the physical field station")
	game.handle_key(KEY_E)
	game._refresh_ui()
	check(record.started and str(record.route).is_empty() and game.hud.bearing.text.contains("handline"),"station starts normal survey and hands pin to handline")
	check(await walk([Survey.HANDLINE]),"handline trail actually reachable")
	game.handle_key(KEY_E)
	check(record.line and game.state.count("wood")==2 and game.field_survey.line_view.visible,"relay timber buys a real visual handline for two wood")
	game.task_elapsed=11.0
	check(await walk([Vector2(-17,-8),Survey.CUT]),"normal motor traverses the gust using the line")
	game.handle_key(KEY_E)
	check(record.route=="wind" and game.state.health==100,"physical bearing and no gust damage with equipment")
	game.handle_key(KEY_I)
	check(click("relay-chart") and game.shell.actions.has("relay-survey") and not game.shell.actions.has("relay-ridge"),"chart follows recorded field evidence instead of offering obsolete proposals")
	check(click("relay-survey") and game.hud.bearing.text.contains("glass gauge"),"in-progress chart can pin the actual remaining stop")
	check(await walk([Vector2(-25,-8.4),Survey.GAUGE]),"glass gauge can be reached")
	game.handle_key(KEY_E)
	check(record.read and not record.returned and game.state.count("water")==0,"no water before returning evidence")
	check(await walk([Vector2(-25,-8.4),Survey.CUT,Vector2(-17,-8),Survey.HANDLINE,Survey.STATION]),"native walk returns to station")
	game.handle_key(KEY_E)
	check(record.returned and game.state.count("water")==1,"existing return now opens cistern and gives water once")
	game.handle_key(KEY_I)
	check(click("relay-chart") and game.shell.actions.has("relay-water") and not game.shell.actions.has("relay-wind"),"finished chart offers cistern instead of a stale outgoing route")
	await photo("relay-cistern-chart")
	check(click("relay-water") and game.hud.bearing.text.contains("Survey cistern"),"water pin remains useful after survey")
	game.handle_key(KEY_I)
	click("relay-chart")
	check(click("relay-unpin") and game.relay_course.is_empty() and not game.hud.bearing.text.contains("Survey cistern"),"player can clear the optional pin")
	var copy:=preload("res://state.gd").new()
	check(copy.restore(JSON.parse_string(JSON.stringify(game.state.snapshot()))) and Chart.known(copy) and Chart.can_pin(copy,"water"),"discovery and completed outcome restore without a new save field")
	game.start_new_expedition()
	game.screen_story.finish()
	check(game.relay_course.is_empty() and not Chart.known(game.state),"new expedition cannot inherit old chart or pin")
	print("WILDHAVEN RELAY CHART: %d checks, %d failures" % [checks,failed])
	quit(1 if failed else 0)
