extends SceneTree
const Tide = preload("res://physics/ocean_motion.gd")
const State = preload("res://state.gd")
const Audio = preload("res://presentation/soundscape.gd")
const Hud = preload("res://presentation/hud.gd")
const Art = preload("res://presentation/art.gd")
const Grove = preload("res://presentation/grove.gd")
const DT := 1.0/60.0
var game: Node3D
var total := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,message: String) -> void:
	total += 1
	if not ok:
		failures += 1
		printerr("FAIL: ",message)

func position_at(where: Vector3) -> void:
	game.player.position = where
	game.player.velocity = Vector3.ZERO
	game.player.force_update_transform()
	game.tide.reset()
	game.motion.reset()
	game.refresh_window()

func frames(count: int,wish: Vector2,up: bool,down: bool) -> void:
	for i in range(count):
		await physics_frame
		game.step_traversal(wish,false,up,down,DT)

func run() -> void:
	check(Art.depth_byte(Tide.SURFACE+1.0,Tide.SURFACE)==0 and Art.depth_byte(Tide.SURFACE-3.0,Tide.SURFACE)==255,"visual depth encoding clamps")
	check(absf(float(Art.depth_byte(Tide.SURFACE,Tide.SURFACE))/255.0*4.0-1.0)<.01,"shore encoding reconstructs sea level")
	check(Art.wake_amount(Tide.Zone.DRY,Vector3(5,0,0))==0.0 and Art.wake_amount(Tide.Zone.SWIM,Vector3.ZERO)==0.0,"no fake wake on dry ground or idle water")
	check(Art.wake_amount(Tide.Zone.SWIM,Vector3(2.75,0,0))>.7 and Art.wake_amount(Tide.Zone.SWIM,Vector3(100,0,0))==1.0,"wake intensity follows actual velocity and clamps")
	var depth_state:=State.new()
	depth_state.start(54321)
	var depth_img:=Art.water_depth(depth_state,{Vector2i.ZERO:true},Vector2i.ZERO,Tide.SURFACE)
	check(depth_img.get_width()==81 and depth_img.get_height()==81 and depth_img.get_format()==Image.FORMAT_RG8,"bounded depth grid")
	check(depth_img.get_pixel(0,0).g==0.0 and depth_img.get_pixel(3,3).g==1.0,"edited columns suppress decorative depth confidence")
	Grove.set_motion_reduced(true)
	check(is_equal_approx(float(Grove.grass_material.get_shader_parameter("motion_scale")),.28) and is_equal_approx(float(Grove.leaf_material.get_shader_parameter("motion_scale")),.28),"reduced motion also applies to foliage")
	Grove.set_motion_reduced(false)
	check(is_equal_approx(float(Grove.grass_material.get_shader_parameter("motion_scale")),1.0),"normal foliage motion restores")
	check(Audio.movement_profile(Tide.Zone.DRY,false,true,true,4.1).kind=="walk","grounded walk profile")
	check(Audio.movement_profile(Tide.Zone.DRY,true,true,true,1.8).offset<-10.0,"quiet steps are quieter, not absent")
	check(Audio.movement_profile(Tide.Zone.WADE,false,true,true,2.0).kind=="wade","wade splash profile")
	check(Audio.movement_profile(Tide.Zone.SWIM,false,false,true,2.75).kind=="swim","swim stroke profile")
	check(Audio.movement_profile(Tide.Zone.SWIM,false,false,false,2.75).is_empty(),"passive water drift is not a stroke")
	check(Audio.movement_profile(Tide.Zone.DRY,false,false,true,4.1).is_empty(),"airborne is not a footstep")
	check(Audio.water_wave(false).data.size()==3520 and Audio.water_wave(true).data.size()==5120,"bounded water one-shots")
	check(Audio.air_wave().data.size()==7360,"bounded oxygen cue")
	check(Audio.dry_surface(true,10.,0.)=="concrete" and Audio.dry_surface(false,.4,0.)=="sand" and Audio.dry_surface(false,2.,0.)=="earth","acoustic bands select indoor, low shore and higher ground")
	var sand_a:=Audio.terrain_foot("sand",0)
	var sand_b:=Audio.terrain_foot("sand",1)
	check(sand_a.data.size()==2880 and sand_a.data!=sand_b.data,"bounded distinct sand clips")
	check(sand_a.data==Audio.terrain_foot("sand",0).data,"original footstep bank deterministic")
	var warning:Dictionary=Audio.oxygen_warning(false,25.0,true)
	check(warning.trigger and warning.latched,"early oxygen warning")
	check(not Audio.oxygen_warning(true,10.0,true).trigger,"low air does not repeat cue")
	check(Audio.oxygen_warning(true,30.0,false).latched and not Audio.oxygen_warning(true,45.0,false).latched,"reset only after air recovery")
	check(Hud.air_copy(true,20.0,true,false).contains("SURFACE (Space)") and Hud.air_copy(true,20.0,true,true).contains("SURFACE (A)"),"critical air action fits current device")
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input = true
	position_at(Vector3(-40,-0.65,-40))
	for i in range(33):
		await physics_frame
	check(game.ground(-40,-40)<-2.9,"actual generated seabed under the deep spot")
	check(Tide.classify(-3.0,0.45,false) == Tide.Zone.DRY and Tide.classify(-0.32,-0.22,false) == Tide.Zone.WADE,"dry and wading zones depend on surface and the actual floor")
	check(Tide.classify(-15.0,-15.0,true) == Tide.Zone.DRY,"underground prologue does not flood from its Y coordinate")
	await frames(108,Vector2.ZERO,false,true)
	var deepest: float = game.player.position.y
	var low_air: float = game.state.breath
	check(game.tide.zone==Tide.Zone.SWIM and deepest<-1.55,"live CharacterBody dives below the visible sea")
	check(low_air<96.0 and Tide.wet_eye(deepest),"air drains only with the head underwater")
	var health: int = game.state.health
	game.state.breath = 0.0
	await frames(72,Vector2.ZERO,false,true)
	check(game.state.health < health and game.player.position.y < -1.5,"depleted air damages without teleporting the diver")
	await frames(98,Vector2.ZERO,true,false)
	var surfaced: float = game.player.position.y
	check(surfaced > -0.54 and game.state.breath>12.0,"ascend input resurfaces and restores air")
	var initial := game.player.position.z as float
	await frames(90,Vector2(0,1),false,false)
	var dist: float = game.player.position.z-initial
	check(dist>2.35 and dist<4.45,"native swimming moves horizontally at the bounded cap")
	check(game.avatar.rotation.x < -0.65,"active swim animation tilts body out of the standing pose")
	var dry := Tide.swim_velocity(Vector3.ZERO,Vector2.ZERO,-1.0,0.0,-2.9,DT)
	check(dry.y>0.0,"release naturally rises instead of staying at arbitrary depth")
	var floating := game.loose_props.items.trail_crate as RigidBody3D
	var sinking := game.loose_props.items.drift_stone as RigidBody3D
	game.loose_props.freeze_state(false)
	floating.position = Vector3(-41,-0.9,-40)
	sinking.position = Vector3(-39,-0.9,-40)
	for body in [floating,sinking]:
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
		body.sleeping = false
	for i in range(45):
		await physics_frame
		game.loose_props.apply_tide(game)
	check(floating.position.y>-0.6 and sinking.position.y<-1.3,"native crate floats upward while the stone sinks under the same sea level")
	game.loose_props.freeze_state(true)

	position_at(Vector3(-54,-0.62,-22))
	for i in range(34):
		await physics_frame
	var seen_wade := false
	var seen_dry := false
	for i in range(415):
		await physics_frame
		game.step_traversal(Vector2(0,1),false,false,false,DT)
		seen_wade = seen_wade or game.tide.zone == Tide.Zone.WADE
		seen_dry = seen_dry or game.tide.zone == Tide.Zone.DRY
	check(seen_wade and seen_dry and game.player.position.z > -11.0,"a real generated coast supports swim-to-wade-to-walk without teleport")
	var record: Dictionary = game.state.snapshot()
	record.breath = 42.5
	var restored := State.new()
	check(restored.restore(JSON.parse_string(JSON.stringify(record))) and restored.breath==42.5,"air persists in checkpoint version six")
	record.version = 5
	record.erase("breath")
	check(restored.restore(record) and restored.breath==100.0,"older saves migrate with full breath")
	record.breath = -1
	check(not restored.restore(record),"invalid air value is rejected")
	print("OCEAN native dive_y=%.3f air=%.1f surfaced_y=%.3f swim_1_5s_m=%.3f float_y=%.3f stone_y=%.3f shore_z=%.3f" % [
		deepest,low_air,surfaced,dist,floating.position.y,sinking.position.y,game.player.position.z])
	print("WILDHAVEN OCEAN: %d checks, %d failures" % [total,failures])
	quit(1 if failures else 0)
