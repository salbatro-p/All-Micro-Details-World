extends SceneTree
const State = preload("res://state.gd")
const Hud = preload("res://presentation/hud.gd")
const Site = preload("res://tests/coast_site.gd")
var total := 0
var errors := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,what: String) -> void:
	total+=1
	if not ok:
		errors+=1
		printerr("FAIL: ",what)

func run() -> void:
	var story := State.new()
	story.start(54321)
	check(Hud.next_step(story,true,false,false)[1].contains("library"),"shelter directs the player to the library")
	check(Hud.next_step(story,true,true,false)[0]=="Open the bulkhead","read state changes objective")
	check(Hud.next_step(story,false,false,false)[1].contains("Wood 0/2"),"live initial recipe counts")
	story.add("wood",20)
	story.add("stone",15)
	story.add("fiber",2)
	check(Hud.next_step(story,false,false,false)[1].contains("pack (I)"),"keyboard hint identifies the actual Field Kit binding when affordable")
	check(Hud.next_step(story,false,false,true)[1].contains("Open Kit") and not Hud.next_step(story,false,false,true)[1].contains("(I)"),"gamepad hint identifies Kit without a keyboard binding")
	check(story.craft("axe") and Hud.next_step(story,false,false,false)[0]=="Set up a workbench","real axe recipe advances objective")
	check(story.craft("bench") and Hud.next_step(story,false,false,false)[0]=="Craft a stone hammer","real bench adds a tool progression step")
	check(story.craft("hammer") and Hud.next_step(story,false,false,false)[0]=="Find quartz","quarry tool advances the objective to quartz")
	check(story.collect("starter-5","quartz",4) and Hud.next_step(story,false,false,false)[0]=="Build a lens","sample unlocks lens direction")
	check(story.craft("lens") and Hud.next_step(story,false,false,false)[0]=="Run the optics experiment","lens enables evidence step")
	check(story.experiment_optics() and Hud.next_step(story,false,false,false)[0]=="Power the gateway","experiment advances objective")
	check(story.craft("beacon") and Hud.next_step(story,false,false,false)[0]=="Connect the field circuit","beacon reveals the actual unconnected foundation circuit objective")
	# The same ledger used by the station must advance the HUD after installation.
	var WorksRules=preload("res://settlement/works_ledger.gd")
	var circuit: Dictionary=WorksRules.record(story)
	circuit.built={"rotor":true,"pump":true,"bed":true}
	check(Hud.next_step(story,false,false,false)[0]=="Commission the field circuit","connected circuit advances guidance to commissioning")
	circuit.enabled=true
	check(Hud.next_step(story,false,false,false)[0]=="Refill the intake","commissioned dry circuit advances to actual water requirement")
	var game: Node3D = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input = true
	game.player.position = Vector3(-62.4,game.ground(-62.4,-5.45)+0.08,-5.45)
	game.refresh_window()
	for i in range(28):
		await physics_frame
	game.set_message("Remeshing the world")
	check(game.hud.interaction.text.contains("Wood") and game.hud.notice.text=="Remeshing the world","temporary events no longer overwrite the objective")
	var groups := {"GroveGroundCover":0,"GroveCedar":0,"GroveBroadleaf":0,"GroveTrunks":0}
	for chunk in game.chunks.values():
		for group in groups:
			var child: Node = chunk.get_node_or_null(group)
			if child is MultiMeshInstance3D:
				groups[group] += child.multimesh.instance_count
			elif child is StaticBody3D:
				groups[group] += child.get_child_count()
	check(groups.GroveGroundCover > 100 and groups.GroveGroundCover <= 108*25,"deterministic ground cover stays within the per-chunk budget")
	check(groups.GroveCedar>0 and groups.GroveBroadleaf>0 and groups.GroveTrunks>0,"both native canopy profiles render with retained collision bodies")
	var cached_id: Vector2i=game.chunks.keys()[0]
	var original_mesh: ArrayMesh=game.chunks[cached_id].mesh
	var before_hits: int=game.terrain_residency.mesh_hits
	var old_chunk: MeshInstance3D=game.chunks[cached_id]
	game.scene_world.remove_child(old_chunk)
	old_chunk.queue_free()
	game.chunks.erase(cached_id)
	game.create_chunk(cached_id)
	check(game.chunks[cached_id].mesh==original_mesh and game.terrain_residency.mesh_hits==before_hits+1,"returning to a resident height chunk reuses exact mesh")
	var has_collider:=false
	for child in game.chunks[cached_id].get_children():
		if child is StaticBody3D and (child.collision_layer&32)!=0:
			has_collider=true
	check(has_collider,"cached terrain still rebuilds native collision")
	var old_generation: int=game.terrain_residency.generation
	Site.dig_basin(game)
	check(game.terrain_residency.generation>old_generation,"canonical excavation invalidates previous terrain cache")
	var Art=preload("res://presentation/art.gd")
	var origin: Vector2i=game.terrain_residency.last_depth_origin
	var full:=Art.water_depth(game.state,game.coastal.columns,origin,game.SEA)
	check(game.terrain_residency.last_depth_image!=null and game.terrain_residency.last_depth_image.get_data()==full.get_data(),"post-excavation coastal depth matches authoritative fresh image")
	var edited_clean := true
	for id in game.volume_window:
		if game.chunks.has(id):
			edited_clean = edited_clean and game.chunks[id].get_node_or_null("GroveGroundCover")==null
	check(edited_clean,"ground cover does not float above fresh excavation")
	var Skin = preload("res://presentation/palette.gd")
	check(game.hud.theme==Skin.theme_for_game() and game.shell.theme==game.hud.theme and game.asag.theme==game.hud.theme,"all three UI roots share the same visual theme resource")
	check(Skin.surface("idle")==Skin.surface("idle") and Skin.surface("idle").texture!=Skin.surface("primary").texture,"nine-slice states reuse cached source artwork")
	game.hud.exploration_hints=false
	game.hud.set_survey_line("")
	game.hud.set_wildlife_line("")
	game.hud.set_build_line("")
	game.hud.show_state(game.state,false,false,"","",0.0,false)
	check(not game.hud.mission_box.visible,"free exploration hides empty mission chrome")
	game.hud.set_wildlife_line("WARNING")
	game.hud.show_state(game.state,false,false,"","",0.0,false)
	check(game.hud.mission_box.visible and game.hud.wildlife_line.visible and game.hud.wildlife_card.visible,"danger remains visible with optional guidance disabled")
	game.hud.set_wildlife_line("")
	check(not game.hud.wildlife_card.visible,"cleared threat removes its card")
	game.hud.set_bearing("Field station / 20m LEFT",PI/2.,20.)
	game.hud.show_state(game.state,false,false,"","",0.,false)
	check(game.hud.compass_strip.target_active and game.hud.compass_strip.target_distance==20.,"graphical compass receives measured target data")
	game.hud.set_bearing("")
	game.hud.show_state(game.state,false,false,"","",0.,false)
	check(not game.hud.compass_strip.target_active,"absent guidance removes target marker")
	game.hud.reduced_motion=true
	game.hud.impact_feedback("Hard landing")
	check(game.hud.impact_fx.color.a==0.,"reduced motion disables damage vignette")
	var Film = preload("res://campaign/first_light_cinematic.gd")
	check(Film.cut_opacity(6.5,false)>.9 and Film.cut_opacity(8.,false)==0. and Film.cut_opacity(6.5,true)==0.,"cut fade is bounded and respects reduced motion")
	game.hud.clear_gather_receipt()
	game.hud.gather_receipt("wood",1,1)
	check(game.hud.pickup_panel.modulate.a==1.0,"reduced motion makes receipt immediately opaque")
	game.hud.clear_gather_receipt()
	game.hud.update_vitals([100,12,5],false)
	check(game.hud.vital_warning_key=="water" and game.hud.vital_warning_panel.visible and game.hud.meters[2].value==5.,"actual low hydration is visible independently of guidance")
	game.hud.update_vitals([100,0,90],false)
	check(game.hud.vital_warning_key=="depleted","depleted supply gets priority")
	game.hud.update_vitals([100,100,100],false)
	check(not game.hud.vital_warning_panel.visible,"normal vitals clear urgent warning")
	game.hud.supply_receipt("water",8,1)
	check(game.hud.pickup_label.text=="+8 hydration  |  1 left","consumption receipt reports measured capped gain")
	game.hud.clear_gather_receipt()
	game.hud.show_harvest_progress("quartz",1,2,true)
	check(game.hud.harvest_segments.get_child_count()==2 and game.hud.harvest_count==1 and game.hud.reticle.harvest_hit,"segmented HUD matches committed count and contact flash")
	check(game.hud.harvest_panel.anchor_left==1. and game.hud.action_panel.anchor_left==1. and game.hud.harvest_panel.offset_bottom<game.hud.action_panel.offset_top,"harvest and prompt occupy independent right-side lanes")
	game.hud.show_harvest_progress("",0,0,false)
	check(not game.hud.harvest_panel.visible and not game.hud.reticle.harvest_hit,"target loss clears harvest feedback")
	check(game.hud.action_panel.anchor_left==.5,"ordinary interaction returns to normal central anchor")
	game.hud.exploration_hints=true
	game.hud.size = Vector2(650.0,450.0)
	game.hud.reflow()
	game._refresh_ui()
	check(not game.hud.kit_panel.visible and not game.hud.controls_group.visible and not game.hud.compass.is_visible_in_tree(),"compact HUD prioritizes mission and survival instead of panel overlap")
	print("WILDHAVEN PRESENTATION: %d checks, %d failures %s" % [total,errors,groups])
	quit(1 if errors else 0)
