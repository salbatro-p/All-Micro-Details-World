extends Node3D
## Presentation of coastal squalls from earned gameplay time. No physics or saved state writes.
const Grove=preload("res://presentation/grove.gd")
var game:Node3D
var rain:CPUParticles3D
var accumulator:=0.0
var cloudiness:=0.0
var wetness:=0.0
var wind_strength:=1.0
var roof_blocked:=false

static func climate(seed_value:int,tick:float) -> Vector3:
	# The opening remains clear, followed by deterministic, gentle passing squalls.
	var phase:=fposmod(tick+float(absi(seed_value)%71),720.0)
	var cloud:=smoothstep(180.0,260.0,phase)*(1.0-smoothstep(420.0,540.0,phase))
	var shower:=smoothstep(270.0,305.0,phase)*(1.0-smoothstep(370.0,420.0,phase))
	return Vector3(cloud,shower,1.0+cloud*.65)

func setup(owner_game:Node3D) -> void:
	game=owner_game
	name="CoastalWeather"
	if DisplayServer.get_name()=="headless": return
	rain=CPUParticles3D.new()
	rain.name="LocalRain"
	rain.amount=220
	rain.lifetime=.70
	rain.preprocess=.7
	rain.emitting=false
	rain.local_coords=false
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents=Vector3(7,.3,7)
	rain.direction=Vector3(.13,-1,.045)
	rain.spread=2.0
	rain.initial_velocity_min=15.0
	rain.initial_velocity_max=19.0
	rain.gravity=Vector3(0,-2,0)
	rain.randomness=.6
	rain.visibility_aabb=AABB(Vector3(-10,-12,-10),Vector3(20,16,20))
	rain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var drop:=QuadMesh.new()
	drop.size=Vector2(.012,.30)
	var material:=StandardMaterial3D.new()
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color=Color(.64,.77,.87,.35)
	material.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	drop.material=material
	rain.mesh=drop
	add_child(rain)

func tick(delta:float) -> void:
	if not is_instance_valid(game): return
	var outside:bool=not game.inside_shelter and not game.under_camera and game.state.occupied=="overworld"
	var paused:bool=game.shell.visible or game.asag.visible or game.lock_input or game.story_playing()
	if rain!=null:
		rain.global_position=game.player.global_position+Vector3(0,8,0)
		rain.speed_scale=0.0 if paused else 1.0
		rain.visible=outside and not game.prefs.values.reduced_motion and not roof_blocked
		rain.emitting=rain.visible and wetness>.08
	if paused: return
	accumulator+=delta
	if accumulator<.20: return
	accumulator=0.0
	var weather:=climate(game.state.seed_value,float(game.state.tick)+game.task_elapsed)
	cloudiness=weather.x if outside else 0.0
	wetness=weather.y if outside else 0.0
	wind_strength=weather.z if outside else 1.0
	Grove.leaf_material.set_shader_parameter("weather_wind",wind_strength)
	Grove.cedar_material.set_shader_parameter("weather_wind",wind_strength)
	Grove.grass_material.set_shader_parameter("weather_wind",wind_strength)
	game.terrain_material.set_shader_parameter("environment_wetness",wetness)
	for material in preload("res://presentation/art.gd").materials.values():
		material.set_shader_parameter("environment_wetness",wetness)
	var sky_material:ShaderMaterial=game.world_environment.sky.sky_material
	sky_material.set_shader_parameter("overcast",cloudiness)
	sky_material.set_shader_parameter("cloud_offset",Vector2(float(game.state.tick)+game.task_elapsed,0)*.0008)
	if outside:
		game.world_environment.fog_density=lerpf(.006,.012,cloudiness)
		game.world_environment.fog_light_color=Color("#a0b4be").lerp(Color("#829da9"),cloudiness)
		game.review_sun.light_energy=lerpf(1.62,.88,cloudiness)
		game.world_environment.ambient_light_energy=lerpf(.57,.65,cloudiness)
	if is_instance_valid(game.ocean):
		game.ocean.material_override.set_shader_parameter("rain_amount",wetness)
	if rain!=null and outside:
		rain.mesh.material.albedo_color=Color(.64,.77,.87,.35*wetness)
		var ray:=PhysicsRayQueryParameters3D.create(game.player.global_position+Vector3.UP*1.5,game.player.global_position+Vector3.UP*15.0,1)
		roof_blocked=not game.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
