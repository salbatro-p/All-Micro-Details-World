extends SceneTree
const Bearing = preload("res://expedition/field_bearing.gd")
const Survey = preload("res://expedition/survey_ledger.gd")
const Works = preload("res://settlement/works_ledger.gd")
const Shore = preload("res://presentation/first_shore.gd")
const State = preload("res://state.gd")
var count := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(valid: bool, why: String) -> void:
	count+=1
	if not valid:
		failures+=1
		printerr("FAIL ",why)

func run() -> void:
	var sample := State.new()
	sample.start(54321)
	var arch := Vector2(18,10)
	var quartz := Vector2(9,1)
	var station := Vector2(-10,-7)
	var a := {"title":"Arch","at":Vector2(0,-4)}
	check(Bearing.reading(Vector2.ZERO,0,a)=="Arch  /  4m  AHEAD","north facing matches -z")
	check(Bearing.reading(Vector2.ZERO,PI/2,a).ends_with("RIGHT"),"turning left puts north to the right")
	check(Bearing.reading(Vector2.ZERO,-PI/2,a).ends_with("LEFT"),"turning right puts north to the left")
	check(Bearing.reading(Vector2.ZERO,PI,a).ends_with("BEHIND"),"wrapped rear direction")
	check(Bearing.reading(Vector2(0,-3),0,a).ends_with("NEARBY"),"inside two meter prompt radius")
	check(Bearing.reading(Vector2.ZERO,0,{}).is_empty(),"no objective produces no compass line")
	check(Bearing.target(sample,Vector2.ZERO,arch,quartz).is_empty(),"no spoiler before tool phase")
	check(not sample.world().has("field_survey") and not sample.world().has("island_works"),"bearing lookup is read-only")
	sample.world().buildings.merge({"axe":true,"bench":true,"hammer":true})
	check(Bearing.target(sample,Vector2.ZERO,arch,quartz).at==quartz,"quartz target comes from real starter site")
	Survey.act(sample,"start")
	check(Bearing.target(sample,station,arch,quartz).at==quartz,"optional route choice cannot hide the main objective")
	for route: String in ["ridge","wind"]:
		Survey.record(sample).route=""
		Survey.act(sample,route)
		check(Bearing.target(sample,station,arch,quartz).at==Vector2(-29,-9),"gauge target works for "+route)
	Survey.act(sample,"read")
	check(Bearing.target(sample,station,arch,quartz).at==station,"returning gauge reading points to station")
	Survey.act(sample,"return")
	check(Bearing.target(sample,station,arch,quartz).at==quartz,"completion restores campaign target")
	sample.knowledge.quartz_observed=true
	check(Bearing.target(sample,station,arch,quartz).is_empty(),"already collected quartz stops advertising")
	sample.world().buildings.beacon=true
	check(Bearing.target(sample,station,arch,quartz).at==Works.STATION,"real Foundation Works position")
	var work := Works.record(sample)
	work.flow=8
	work.harvests=1
	check(Bearing.target(sample,station,arch,quartz).at==arch,"file trial target after real state thresholds")
	work.filed=true
	check(Bearing.target(sample,station,arch,quartz).is_empty(),"no breadcrumb after trial is filed")
	var stone := Shore.stone_mesh()
	check(stone.get_aabb().size.is_equal_approx(Vector3.ONE),"beveled mesh world dimensions are well-defined")
	check(stone.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==180,"closed beveled meshes keep budget")
	var game: Node3D = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	game.state.world().buildings.merge({"axe":true,"bench":true,"hammer":true},true)
	game._refresh_ui()
	check(game.hud.bearing.visible and game.hud.bearing.text.begins_with("Quartz outcrop"),"runtime HUD reads actual world")
	var gate_at: Vector3=game.gateway_collision.position
	var space := game.get_world_3d().direct_space_state
	for i in range(4):
		await physics_frame
	for direction in [-1.0,1.0]:
		var cap:=gate_at+Vector3(0,2.70,0)
		var edge:=gate_at+Vector3(1.08,2.60,0)
		var ray := PhysicsRayQueryParameters3D.create(cap+Vector3.BACK*direction,cap-Vector3.BACK*direction,1)
		var hit:=space.intersect_ray(ray)
		check(not hit.is_empty() and hit.collider.name=="GatewayFrame","solid cap matches stone on both sides")
		ray.from=edge+Vector3.BACK*direction
		ray.to=edge-Vector3.BACK*direction
		check(space.intersect_ray(ray).is_empty(),"upper outer corner no longer has an invisible lintel")
	game.start_intro()
	game._refresh_ui()
	check(not game.hud.bearing.visible,"no route guidance below ground")
	print("WILDHAVEN FIRST LIGHT V14: %d checks, %d failures" % [count,failures])
	quit(1 if failures else 0)
