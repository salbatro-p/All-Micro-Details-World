extends SceneTree
## Exercises production trees, streamed forest and gateway, not substitute test boxes.
var game: Node3D
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, title: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ",title)

func await_physics(number: int) -> void:
	for i in range(number):
		await physics_frame

func cast_name(from: Vector3,to: Vector3) -> String:
	var query := PhysicsRayQueryParameters3D.create(from,to,1)
	var hit := game.get_world_3d().direct_space_state.intersect_ray(query)
	return "" if hit.is_empty() else str(hit.collider.name)

func move_capsule(from: Vector3, to: Vector3) -> Dictionary:
	var actor: CharacterBody3D = game.player
	actor.position = from
	actor.velocity = Vector3.ZERO
	actor.force_update_transform()
	var hit := actor.move_and_collide(to-from)
	return {"id":"" if hit == null else str(hit.get_collider().name),"distance":actor.position.distance_to(from)}

func run() -> void:
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input = true
	await await_physics(33)
	var trunk_y: float = game.ground(4.0,3.0)
	var trunk_ray := cast_name(Vector3(3.0,trunk_y+1.25,3.1),Vector3(5.2,trunk_y+1.25,3.1))
	check(trunk_ray=="ResourceTrunk_0","starter tree directly occupies its visible trunk")
	var tree := move_capsule(Vector3(2.5,trunk_y+0.47,3.1),Vector3(5.45,trunk_y+0.47,3.1))
	check(tree.id=="ResourceTrunk_0" and tree.distance<1.48,"same Anfa capsule cannot walk through starter tree")

	var forest_shape: CollisionShape3D
	var forest_chunk: MeshInstance3D
	for chunk in game.chunks.values():
		var group: Node = chunk.get_node_or_null("GroveTrunks")
		if group != null and group.get_child_count()>0:
			forest_shape = group.get_child(0)
			forest_chunk = chunk
			if forest_shape.position.length() > 16.0:
				break
	check(is_instance_valid(forest_shape),"instanced forest emits native trunk shapes")
	if is_instance_valid(forest_shape):
		var at := forest_shape.global_position
		var axis := forest_shape.global_basis.x.normalized()
		check(cast_name(at-axis*0.43,at+axis*0.43)=="GroveTrunks","a streamed trunk physically blocks a world query")

	var gate: Node3D = game.gateway_collision
	var y: float = gate.position.y
	var before_gate := Vector3(18,y+0.23,8.25)
	var behind_gate := Vector3(18,y+0.23,11.65)
	check(not game.is_gateway_open() and gate.seal.visible,"closed gateway is visually and physically identified")
	check(cast_name(Vector3(18,y+1.0,8.25),Vector3(18,y+1.0,11.65))=="GatewaySeal","solid center spans locked arch")
	var blocked := move_capsule(before_gate,behind_gate)
	check(blocked.id=="GatewaySeal" and blocked.distance<1.48,"Anfa cannot ghost through the locked center")
	game.player.position = Vector3(18,y+0.13,8.4)
	game.handle_key(KEY_G)
	check(game.state.occupied=="overworld","action prompt cannot bypass progression")

	check(game.state.collect("starter-0","wood",6),"tree collection fixture uses game action state")
	game.build_markers()
	await await_physics(3)
	check(cast_name(Vector3(3.0,trunk_y+1.25,3.1),Vector3(5.2,trunk_y+1.25,3.1))!="ResourceTrunk_0","harvest removed the hitbox with the mesh")
	game.state.world().buildings.bench = true
	game.state.knowledge.optics_tested = true
	game.state.add("wood",12)
	game.state.add("stone",8)
	game.state.add("glass",1)
	game.handle_key(KEY_5)
	await await_physics(3)
	check(game.state.world().buildings.has("beacon") and gate.can_pass and not gate.seal.visible,"real recipe opens the visible lock and collider")
	var clear := move_capsule(before_gate,behind_gate)
	check(clear.id=="" and clear.distance>3.2,"unlocked arch center has capsule clearance")
	var pillar := move_capsule(before_gate+Vector3(-0.97,0,0),behind_gate+Vector3(-0.97,0,0))
	check(pillar.id=="GatewayFrame" and pillar.distance<1.45,"unlocked arch keeps its side columns solid")
	game.player.position = Vector3(18,y+0.15,9.5)
	game.handle_key(KEY_G)
	await await_physics(3)
	check(game.state.occupied=="far_shore" and game.gateway_collision.can_pass,"existing crossing works; far-side return is open")
	check(not is_instance_valid(forest_chunk) or not forest_chunk.is_inside_tree(),"forest collider is removed when its world unloads")
	print("OBJECT COLLISION tree=%s@%.3f closed_gate=%s@%.3f open_center=%s@%.3f open_pillar=%s@%.3f" % [tree.id,tree.distance,blocked.id,blocked.distance,clear.id,clear.distance,pillar.id,pillar.distance])
	print("WILDHAVEN OBJECT COLLISION: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
