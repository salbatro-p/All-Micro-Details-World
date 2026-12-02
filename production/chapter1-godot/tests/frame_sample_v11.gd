extends SceneTree
## Short graphics/traversal sample, not the 5-minute shipping performance gate.
var game: Node3D

func _initialize() -> void:
	call_deferred("run")

func at(x: float,z: float,angle: float) -> void:
	game.player.position=Vector3(x,game.ground(x,z)+0.12,z)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.yaw.rotation.y=angle
	game.refresh_window()

func quantile(data: Array[float],q: float) -> float:
	return data[clampi(ceili(float(data.size())*q)-1,0,data.size()-1)]

func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	root.size=Vector2i(1280,720)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process_input(false)
	game.set_process_unhandled_input(false)
	game.shell.hide()
	at(9.0,-9.7,-1.54)
	for i in range(75):
		await process_frame
	var samples: Array[float]=[]
	var peak_meshes := 0
	var previous:=Time.get_ticks_usec()
	Input.action_press("wild_forward",0.70)
	for i in range(720):
		await process_frame
		var now:=Time.get_ticks_usec()
		samples.append(float(now-previous)/1000.0)
		previous=now
		if i%15==0:
			peak_meshes=maxi(peak_meshes,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		if i==220:
			at(-24.5,-15.7,0.40)
		if i==460:
			at(15.8,7.3,-2.60)
	Input.action_release("wild_forward")
	samples.sort()
	print("WILDHAVEN v11 720p exploratory sample: n=%d elapsed_ms=%.1f p50=%.2f p95=%.2f p99=%.2f peak_draw_calls_observed=%d" % [samples.size(),samples.reduce(func(sum: float,next: float)->float:return sum+next,0.0),quantile(samples,0.50),quantile(samples,0.95),quantile(samples,0.99),peak_meshes])
	quit()
