extends SceneTree
const Guide=preload("res://presentation/course_guide.gd")
const Bearing=preload("res://expedition/field_bearing.gd")
const State=preload("res://state.gd")
const Audio=preload("res://presentation/soundscape.gd")
const Grove=preload("res://presentation/grove.gd")
const Shore=preload("res://presentation/first_shore.gd")
const Landmarks=preload("res://presentation/limestone_landmarks.gd")
const Art=preload("res://presentation/art.gd")
const Forms=preload("res://presentation/anfa_forms.gd")
const Anfa=preload("res://presentation/anfa.gd")
const Gateway=preload("res://physics/gateway.gd")
var failures:=0
var checks:=0
func check(ok:bool,detail:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+detail)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	check(Guide.route("food",false,false,false)[0]=="Find food & water","forage")
	check(Guide.route("food",true,true,false)[0]=="Establish a camp","no nonexistent garden")
	check(Guide.route("food",true,true,false,true)[0]=="Plant your first crop","plant")
	check(Guide.route("food",false,false,false,true,true)[0]=="Let the berry bed grow","growth")
	check(Guide.route("food",false,false,false,true,false,true)[0]=="Collect your harvest","harvest first")
	check(Guide.route("coast",false,false,true)[1].contains("lower path"),"both coast options")
	check(Guide.arch_note(false,false,false).contains("Quartz"),"early arch clue")
	check(Guide.arch_note(true,false,false).contains("ASAG"),"experiment clue")
	check(Guide.arch_note(true,true,false).contains("beacon"),"beacon clue")
	var heading:float=Guide.opening_heading(Vector2.ZERO,Vector2(0,3),Vector2(18,10))
	var forward:=Vector2(-sin(heading),-cos(heading))
	check(forward.dot(Vector2(0,1))>.8 and forward.dot(Vector2(18,10).normalized())>.8,"opening heading balances nearby supplies and distant arch")
	var resource_rows:Array=[[0,3,"fiber",3,"reed fiber"],[18,10,"stone",1]]
	check(Guide.pin_matches_resource({"title":"Reed Fiber","at":Vector2(0,3)},resource_rows,0),"same local target avoids duplicate bearing")
	check(not Guide.pin_matches_resource({"title":"Arch","at":Vector2(18,10)},resource_rows,0),"unrelated landmark bearing stays")
	check(not Guide.pin_matches_resource({"title":"Fiber regrows in 5s","at":Vector2(0,3)},resource_rows,0),"renewal bearing stays")
	check(not Guide.pin_matches_resource({},resource_rows,-1),"invalid target never suppresses bearing")
	var west := Bearing.measurement(Vector2.ZERO,0.,{"title":"West","at":Vector2(-20,0)})
	var east := Bearing.measurement(Vector2.ZERO,0.,{"title":"East","at":Vector2(20,0)})
	check(is_equal_approx(west.relative,PI/2.) and is_equal_approx(east.relative,-PI/2.) and west.distance==20.,"compass uses the camera's signed left/right convention")
	var Compass = preload("res://presentation/field_compass.gd")
	check(Compass.marker_x(west.relative,240.)<120. and Compass.marker_x(east.relative,240.)>120.,"marker appears on the correct side and clips to the scale")
	check(Bearing.measurement(Vector2.ZERO,0.,{}).is_empty(),"no fake waypoint when guidance is absent")
	var state:=State.new()
	state.start(54321)
	var supplies:Array=[[10,0,"wood",4,"far driftwood"],[1,0,"stone",6,"near flint"]]
	var result:=Bearing.target(state,Vector2.ZERO,Vector2(18,10),Vector2(9,1),supplies)
	check(str(result.get("title","")).to_lower()=="near flint","nearest missing loose supply")
	check(state.count("wood")==0 and state.count("stone")==0,"guidance never grants stock")
	var forage:Array=[[0,7,"water",4],[3,7,"berries",4]]
	check(Guide.food_target(state,Vector2.ZERO,forage,[0,1]).get("title","")=="Forage water","nearest missing food/water")
	state.add("water",1)
	check(Guide.food_target(state,Vector2.ZERO,forage,[0,1]).get("title","")=="Forage berries","do not pin stocked water")
	state.collect("starter-1","berries",4)
	state.spend({"berries":4})
	check(str(Guide.food_target(state,Vector2.ZERO,forage,[0,1]).get("title","")).contains("160s"),"depleted berries show actual remaining time")
	state.advance(160)
	check(Guide.food_target(state,Vector2.ZERO,forage,[0,1]).get("title","")=="Forage berries","renewed bearing")
	state.add("berries",1)
	check(Guide.food_target(state,Vector2.ZERO,forage,[0,1]).is_empty(),"no pin to stocked supplies")
	var loose:Array=[[2,0,"wood",4,"driftwood"],[1,0,"stone",6,"loose flint"]]
	check(Guide.supply_target(state,Vector2.ZERO,loose,[0,1],State.RECIPES.camp).get("title","")=="Loose Flint","camp materials nearest missing")
	state.add("stone",2)
	check(Guide.supply_target(state,Vector2.ZERO,loose,[0,1],State.RECIPES.camp).get("title","")=="Driftwood","camp materials skip satisfied stone")
	state.add("wood",3)
	check(Guide.supply_target(state,Vector2.ZERO,loose,[0,1],State.RECIPES.camp).is_empty(),"camp materials ready")
	check(Guide.crossing_ahead(Vector2(25,4),true,false,38.3),"bridge offered from near bank")
	check(not Guide.crossing_ahead(Vector2(41,12),true,false,38.3),"lower route does not send player back")
	check(not Guide.crossing_ahead(Vector2(25,4),true,true,38.3),"repaired bridge no longer a task")
	check(not Guide.crossing_ahead(Vector2(25,4),false,false,38.3),"incompatible bridge not offered")
	check(Audio.pickup_pitch("wood")<Audio.pickup_pitch("stone") and Audio.pickup_pitch("stone")<Audio.pickup_pitch("fiber"),"material cues have distinct restrained pitches")
	check(Audio.pickup_pitch("unknown")==1.0,"unknown pickup uses neutral sound")
	var pick:AudioStreamWAV=Audio.reward_wave(false)
	var craft:AudioStreamWAV=Audio.reward_wave(true)
	check(pick.data.size()==2560 and craft.data.size()==5760,"bounded mono PCM")
	check(pick.loop_mode==AudioStreamWAV.LOOP_DISABLED and craft.loop_mode==AudioStreamWAV.LOOP_DISABLED,"one-shot feedback")
	check(not Grove.detail_clear(Vector2.ZERO,[]),"decorative detail leaves spawn clear")
	check(not Grove.detail_clear(Vector2(8,4.5),[]),"decorative detail leaves first path clear")
	check(not Grove.detail_clear(Vector2(18,10),[]),"decorative detail preserves arch silhouette")
	check(not Grove.detail_clear(Vector2(6,8),[[6,8,"wood",1]]),"decorative detail cannot hide a resource")
	check(Grove.detail_clear(Vector2(8,-8),[]),"secondary detail can occupy off-path ground")
	Grove.setup()
	check(Grove.fern_mesh.get_surface_count()==1 and Grove.slate_mesh.get_surface_count()==1,"original detail meshes remain single surface")
	check(Grove.DETAIL_SAMPLES==24,"per-chunk detail candidate budget fixed")
	check(Grove.bloom_mesh.get_surface_count()==1 and Grove.bloom_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==270,"default flowering mesh is cached and bounded")
	check(Grove.grass_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==171,"default grass has nineteen sculpted blades")
	check(Grove.shrub_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==1287 and Grove.SHRUB_SAMPLES==32,"bounded flowering shrub mesh and sampling budget")
	var natural_arch:=Landmarks.natural_arch()
	var sea_stack:=Landmarks.sea_stack()
	check(natural_arch.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==2592 and natural_arch==Landmarks.natural_arch(),"closed cached arch has 864 triangles")
	check(sea_stack.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==864,"closed sea stack has 288 triangles")
	check(natural_arch.get_aabb().size.x>14.0 and natural_arch.get_aabb().size.y>14.0,"monumental arch dimensions")
	var chip: ArrayMesh=Shore.natural_stone(0)
	check(chip==Shore.natural_stone(Shore.ROCK_VARIANTS),"reusable geological mesh cache wraps the variant")
	check(chip!=Shore.natural_stone(1) and chip!=Shore.stone_mesh(),"natural stones vary and remain separate from collision mesh")
	var vertices:PackedVector3Array=chip.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	check(vertices.size()==180,"closed chip has bounded 60 triangles")
	check(chip.get_aabb().size.x<=1.0 and chip.get_aabb().size.y<=1.0 and chip.get_aabb().size.z<=1.0,"secondary chip fits its original scale")
	var tint:=Color("#596970")
	check(Art.geology(tint)==Art.geology(tint) and bool(Art.geology(tint).get_shader_parameter("geological")),"geological material is cached and enabled")
	check(Art.surface(tint,3.7,.23).get_shader_parameter("geological") != true,"masonry material remains unchanged")
	check(Art.masonry(tint)==Art.masonry(tint) and bool(Art.masonry(tint).get_shader_parameter("ruin_masonry")),"worked masonry has its own cached material")
	check(Art.masonry(tint).get_shader_parameter("geological") != true and Art.geology(tint).get_shader_parameter("ruin_masonry") != true,"natural strata and worked stone remain separate")
	var ornament_root:=Node3D.new()
	var motif:=Art.ruin_motif(ornament_root,Vector3.ZERO,Vector3(-PI*.5,0,0),.86)
	check(motif.get_child_count()==4,"two chevrons have bounded four visual bars")
	check(motif.basis.y.dot(Vector3.FORWARD)>.99,"horizontal marker points along local forward")
	var all_visual:=true
	for child in motif.get_children():
		all_visual=all_visual and child is MeshInstance3D
	check(all_visual,"ornament adds no collision or interaction bodies")
	ornament_root.free()
	var gate:=Gateway.new()
	gate.build(Vector3.ZERO,true,false)
	var ornaments:int=0
	for child in gate.seal.get_children():
		if child.name.begins_with("RuinMotif") or child.get_child_count()==4:
			ornaments+=1
	check(gate.seal.visible and ornaments==2 and not gate.center.disabled,"sealed gateway has two face motifs and existing blocker")
	gate.set_access(true)
	check(not gate.seal.visible and gate.can_pass,"opening hides the entire decorated seal")
	gate.free()
	var env:=Environment.new()
	Art.atmosphere(env,false)
	var outdoor_color:Color=env.fog_light_color
	var outdoor_density:float=env.fog_density
	check(outdoor_density<.01 and env.ambient_light_energy>.5,"clear near-field daylight with atmospheric depth")
	check(env.fog_sun_scatter>0.0 and env.fog_aerial_perspective>0.0,"outdoor sun scattering and aerial perspective")
	Art.atmosphere(env,false,true)
	check(env.fog_density>outdoor_density*10.0 and is_equal_approx(env.fog_sky_affect,1.0),"underwater fog remains distinct")
	check(is_zero_approx(env.fog_sun_scatter) and is_zero_approx(env.fog_aerial_perspective),"underwater removes sunlight haze override")
	Art.atmosphere(env,true,true)
	check(is_equal_approx(env.fog_density,.001) and is_zero_approx(env.fog_sky_affect) and env.ambient_light_energy<.2,"interior profile overrides underwater state")
	Art.atmosphere(env,false)
	check(env.fog_light_color==outdoor_color and is_equal_approx(env.fog_density,outdoor_density) and is_equal_approx(env.fog_sky_affect,.12),"return to shore restores all outdoor fog")
	var sun_dir:=Basis.from_euler(Art.FIRST_LIGHT_SUN*PI/180.0).z.normalized()
	check(sun_dir.y>.4 and sun_dir.y<.6 and sun_dir.x<0.0 and sun_dir.z>0.0,"authored sun elevation and azimuth")
	check(Forms.PROFILES.size()==11,"eleven authored character shell profiles")
	var valid_shells:=true
	for key in Forms.PROFILES:
		var mesh: ArrayMesh=Forms.shape(str(key))
		var verts: PackedVector3Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		valid_shells=valid_shells and mesh.get_surface_count()==1 and verts.size()==Forms.PROFILES[key].size()*Forms.SIDES*6 and mesh==Forms.shape(str(key))
	check(valid_shells,"all shell meshes have bounded triangle counts and reuse cache")
	check(Forms.shape("jacket").get_aabb().size.x<.60 and Forms.shape("head").get_aabb().size.y<.40,"jacket and head preserve stand-in envelope")
	var cloth:=Art.character_surface(Color("#dedbd0"))
	check(bool(cloth.get_shader_parameter("object_space_brush")) and Art.surface(Color("#dedbd0")).get_shader_parameter("object_space_brush") != true,"character brush coordinates isolated from world material")
	var avatar:=Anfa.new()
	root.add_child(avatar)
	check(avatar.torso.has_node("Jacket") and avatar.torso.has_node("Pack") and avatar.head_art.has_node("Head"),"actual avatar builds tailored torso, pack and head")
	check(avatar.arms.size()==2 and avatar.forearms.size()==2 and avatar.legs.size()==2 and avatar.boots.size()==2,"existing articulation remains present")
	check(is_equal_approx(avatar.forearms[1].position.length(),avatar.UPPER_ARM) and is_equal_approx(avatar.axe_model.position.length(),avatar.LOWER_ARM),"authored shell does not change axe contact arm lengths")
	check(avatar.axe_model.get_parent()==avatar.forearms[1] and avatar.hammer_model.get_parent()==avatar.forearms[1],"both tools remain attached to original grip")
	var rig=avatar.enable_skin_preview()
	check(rig.get_bone_count()==15 and rig.binding.get_bind_count()==15,"real skeleton has fifteen explicit inverse-rest bindings")
	check(rig.originals.size()==8 and rig.replacements.size()==4,"four weighted garments replace eight rigid shells")
	check(avatar.enable_skin_preview()==rig,"preview enabling is idempotent")
	var arrays_ok:=true
	var mixed:=false
	for garment in rig.replacements:
		var arrays:Array=garment.mesh.surface_get_arrays(0)
		var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		var weights:PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
		var bones:PackedInt32Array=arrays[Mesh.ARRAY_BONES]
		var uv:PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV]
		arrays_ok=arrays_ok and weights.size()==verts.size()*4 and bones.size()==weights.size() and uv.size()==verts.size() and garment.skin==rig.binding
		for j in range(0,weights.size(),4):
			arrays_ok=arrays_ok and absf(weights[j]+weights[j+1]+weights[j+2]+weights[j+3]-1.0)<.0001 and bones[j]>=0 and bones[j]<15 and bones[j+1]>=0 and bones[j+1]<15
			mixed=mixed or (weights[j]>.01 and weights[j+1]>.01)
	check(arrays_ok and mixed,"weighted meshes include normalized mixed joint influences and UVs")
	var forearm_index:int=rig.find_bone("forearm_R")
	avatar.forearms[1].rotation.x=-.81
	rig.sync_pose()
	check(absf(rig.get_bone_pose_rotation(forearm_index).dot(avatar.forearms[1].quaternion))>.999,"existing elbow pose drives skeleton")
	check(avatar.axe_model.get_parent()==avatar.forearms[1],"skin preview does not move tool grip")
	rig.set_preview_visible(false)
	check(rig.originals[0].visible and not rig.replacements[0].visible,"rigid fallback restores without duplicate garments")
	var expression=avatar.enable_face_preview()
	check(avatar.enable_face_preview()==expression,"facial preview enables once")
	check(expression.face.mesh.get_blend_shape_count()==3 and expression.face.mesh.get_surface_count()==1,"three real facial morph targets")
	var face_arrays:Array=expression.face.mesh.surface_get_arrays(0)
	var face_vertices:PackedVector3Array=face_arrays[Mesh.ARRAY_VERTEX]
	var face_indices:PackedInt32Array=face_arrays[Mesh.ARRAY_INDEX]
	check(face_vertices.size()==682 and face_indices.size()==4080,"bounded sculpted head topology")
	var digits_ok:bool=expression.fingers.size()==2
	for hand_digits in expression.fingers:
		digits_ok=digits_ok and hand_digits.size()==5
		for digit in hand_digits: digits_ok=digits_ok and digit.size()==3
	check(digits_ok,"two articulated hands with five three-segment visual digits")
	avatar.carry("axe",1.0)
	var edge_before:Vector3=avatar.axe_edge_world()
	for i in range(12): expression.update_pose(avatar,.05,.9,true,false)
	check(expression.grips[1]>.85 and expression.grips[0]<.5,"visible tool hand alone closes grip")
	check(avatar.axe_edge_world().distance_to(edge_before)<.00001,"secondary motion never moves axe contact")
	var total_weight:float=0.0
	for i in range(3): total_weight+=expression.face.get_blend_shape_value(i)
	check(total_weight>0.0 and total_weight<=1.0,"normalized facial expression budget")
	expression.update_pose(avatar,.1,.4,false,true)
	check(expression.grips[1]<.92,"swim relaxes tool grip")
	expression.set_active(false)
	check(not expression.face_root.visible and expression.old_parts[0].visible,"face fallback restores original parts")
	avatar.free()
	print("EXPEDITION FOCUS: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
