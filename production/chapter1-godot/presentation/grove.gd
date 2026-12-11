extends RefCounted
const Regions=preload("res://frontier/island_regions.gd")
const Recovery=preload("res://frontier/island_recovery.gd")
const TerrainSuitability=preload("res://flora/terrain_suitability.gd")
## Deterministic coastal flora. Only trunk geometry blocks movement; ground cover is decorative.
const Solid = preload("res://physics/world_solids.gd")
const P02=preload("res://art/p02/kit.gd")
const GroundFinish=preload("res://presentation/ground_detail.gd")
const Art = preload("res://presentation/art.gd")
const Leaf = preload("res://presentation/foliage.gdshader")
const Botanical=preload("res://presentation/botanical_canopy.gd")
const CoastReview=preload("res://presentation/coastal_art_review.gd")
static var bark_mesh: CylinderMesh
static var leaf_mesh: ArrayMesh
static var cedar_mesh: ArrayMesh
static var grass_mesh: ArrayMesh
static var fern_mesh: ArrayMesh
static var slate_mesh: ArrayMesh
static var bloom_mesh: ArrayMesh
static var shrub_mesh: ArrayMesh
const SHRUB_SAMPLES:=32
const DETAIL_SAMPLES:=24
const DETAIL_RADIUS:=48.0
static var leaf_material: ShaderMaterial
static var grass_material: ShaderMaterial
static var cedar_material: ShaderMaterial

static func face(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,color: Color) -> void:
	for p in [a,b,c]:
		st.set_color(color)
		st.add_vertex(p)

static func leaves(cedar: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var tiers := 5 if cedar else 3
	for tier in range(tiers):
		var t := float(tier)
		var spread := (0.77-t*0.137) if cedar else (0.63 if tier==1 else 0.41)
		var level := (0.31+t*0.35) if cedar else (-0.23+t*0.25)
		var tip := Vector3(.06*sin(t*2.1),level+(0.74 if cedar else 0.45),.08*cos(t*2.0))
		var bottom := Vector3(0,level-0.25,0)
		for i in range(20):
			var p := edge_point(i,tier,spread,level)
			var q := edge_point(i+1,tier,spread,level)
			var c := Color.WHITE.darkened(0.09*(0.5+0.5*sin(float(i)*2.1+t)))
			# Break the umbrella silhouette into convex, asymmetric shelves.
			var bias := 0.53+0.10*sin(float(i)*1.66+t*1.35)
			var shoulder_a := tip.lerp(p,bias)+Vector3.UP*(.09+.06*sin(float(i)*.83+t))
			var shoulder_b := tip.lerp(q,0.53+0.10*sin(float((i+1)%20)*1.66+t*1.35))+Vector3.UP*(.09+.06*sin(float((i+1)%20)*.83+t))
			face(st,tip,shoulder_a,shoulder_b,c.lightened(.05))
			face(st,shoulder_a,p,q,c.darkened(.05))
			face(st,shoulder_a,q,shoulder_b,c)
			face(st,bottom,q,p,c.darkened(.19))
	st.generate_normals()
	return st.commit()

static func edge_point(i: int,tier: int,radius: float,y: float) -> Vector3:
	var a := float(i%20)*TAU/20.0+float(tier)*0.27
	var r := radius*(0.93+0.14*sin(a*5.0+tier*1.84)+0.17*cos(a*3.0+tier*.72))
	return Vector3(cos(a)*r+sin(tier*2.2)*0.045,y+0.075*cos(a*4.0)+0.09*sin(a*7.0+tier),sin(a)*r)

static func grasses() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i in range(19):
		var a := i*2.4
		var axis := Vector3(cos(a),0,sin(a))
		var side := axis.cross(Vector3.UP)*0.027
		var low := axis*0.034
		var middle := low+axis*0.10+Vector3.UP*(0.22+0.035*(i%3))
		var tip := low+axis*0.29+Vector3.UP*(0.31+0.037*(i%3))
		face(st,low-side,low+side,middle+side*0.54,Color.WHITE.darkened(0.21))
		face(st,low-side,middle+side*0.54,middle-side*0.54,Color.WHITE.darkened(0.13))
		face(st,middle-side*0.54,middle+side*0.54,tip,Color.WHITE)
	st.generate_normals()
	return st.commit()

# Original low, asymmetric fern silhouette, with painted leaflets.
static func ferns() -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for frond in range(5):
		var angle:float=frond*TAU/5.0+.20*sin(frond*2.4)
		var axis:=Vector3(cos(angle),0,sin(angle))
		var side:=axis.cross(Vector3.UP)
		for j in range(1,5):
			var t:float=float(j)/5.0
			var center:=axis*(.42*t)+Vector3.UP*(.12+.34*sin(t*PI*.72))
			var width:float=.095*sin(t*PI)+.025
			for sign_value:float in [-1.0,1.0]:
				var tip:=center+side*sign_value*width+axis*.067-Vector3.UP*.025
				face(st,center-axis*.065,center+axis*.045,tip,Color.WHITE.darkened(.12+.11*t))
		var end:=axis*.49+Vector3.UP*.29
		face(st,end-axis*.10+side*.023,end-axis*.10-side*.023,end,Color.WHITE)
	st.generate_normals()
	return st.commit()

# A small layered shale chip, not a harvestable rock or physics obstacle.
static func slates() -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var bottom:Array[Vector3]=[]
	var upper:Array[Vector3]=[]
	for i in range(7):
		var a:float=TAU*float(i)/7.0
		var radius:float=.45+.065*sin(i*2.7)
		bottom.append(Vector3(cos(a)*radius,-.13,sin(a)*radius*.72))
		upper.append(Vector3(cos(a)*radius*.76,.045+.045*sin(i*1.8),sin(a)*radius*.54))
	for i in range(7):
		var j: int=(i+1)%7
		# Winding follows Godot's clockwise front-face convention.
		face(st,bottom[i],bottom[j],upper[j],Color.WHITE.darkened(.18))
		face(st,bottom[i],upper[j],upper[i],Color.WHITE.darkened(.09))
		face(st,upper[i],upper[j],Vector3(-.045,.14,.025),Color.WHITE)
	st.generate_normals()
	return st.commit()

# Only secondary detail is added; keep useful silhouettes and main corridors clear.
static func detail_clear(p:Vector2,resources:Array) -> bool:
	if p.length()<4.0 or p.length()>DETAIL_RADIUS or p.distance_to(Vector2(18,10))<3.1:
		return false
	for row in resources:
		if p.distance_to(Vector2(row[0],row[1]))<1.45:
			return false
	if p.x>-2.0 and p.x<21.0 and absf(p.y-(p.x*.53+.3))<1.85:
		return false
	if p.x>25.0 and p.x<41.5 and p.y>2.0 and p.y<8.6:
		return false
	if p.x<-9.0 and p.x>-31.0 and p.y<-5.0 and p.y>-16.9:
		return false
	return true

# Original 3D flowering groundcover, with stems and two-tone petal geometry.
static func blooms() -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for stem in range(5):
		var a:float=float(stem)*2.39996
		var radial:=Vector3(cos(a),0,sin(a))
		var side:=radial.cross(Vector3.UP)*.012
		var foot:=radial*.035
		var tip:=radial*(.12+.025*float(stem))+Vector3.UP*(.23+.045*float(stem%3))
		face(st,foot-side,foot+side,tip+side*.6,Color("#528b36"))
		face(st,foot-side,tip+side*.6,tip-side*.6,Color("#65983e"))
		face(st,foot.lerp(tip,.45),foot.lerp(tip,.72)+radial*.10,foot.lerp(tip,.82),Color("#80a84b"))
		var petal:Color=Color("#e77bab") if stem%3==0 else (Color("#a58adf") if stem%3==1 else Color("#fff3d1"))
		for j in range(5):
			var angle:float=float(j)*TAU/5.0+a
			var dir:=Vector3(cos(angle),0,sin(angle))
			var cross_dir:=dir.cross(Vector3.UP)*.026
			var outer:=tip+dir*.065+Vector3.UP*.022
			var shoulder:=tip+dir*.042
			face(st,tip,shoulder-cross_dir,outer,petal)
			face(st,tip,outer,shoulder+cross_dir,petal.lightened(.14))
			var center:=tip+Vector3.UP*.007
			var next_angle:float=angle+TAU/5.0
			face(st,center,center+dir*.017,center+Vector3(cos(next_angle),0,sin(next_angle))*.017,Color("#edb849"))
	st.generate_normals()
	return st.commit()

# Rounded flowering shrubs: green leaf faces and petal faces in one mesh.
static func flowering_shrubs() -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for branch in range(11):
		var a:float=float(branch)*2.39996
		var axis:=Vector3(cos(a),0,sin(a))
		var side:=axis.cross(Vector3.UP)
		var height:float=.28+.24*(.5+.5*sin(branch*2.2))
		var tip:=axis*(.17+.12*sin(branch*1.8))+Vector3.UP*height
		var base:=axis*.035
		face(st,base-side*.015,base+side*.015,tip,Color("#547d35"))
		for l in range(4):
			var t:float=.35+float(l)*.15
			var c:=base.lerp(tip,t)
			var sign_value:float=1.0 if l%2==0 else -1.0
			var v:=side*sign_value*.12+axis*.035
			face(st,c,c+v+Vector3.UP*.065,c+axis*.075,Color("#719644"))
			face(st,c,c+axis*.075,c+v-Vector3.UP*.025,Color("#416f37"))
		for flower in range(3):
			var center:=tip+side*(float(flower)-1.0)*.062+Vector3.UP*(.036*sin(flower*2.0))
			var tint:Color=Color("#d77eae") if branch%3!=0 else Color("#a78cda")
			for petal in range(5):
				var theta:float=float(petal)*TAU/5.0+a
				var radial:=Vector3(cos(theta),.20,sin(theta))
				var cross_dir:=Vector3(-sin(theta),0,cos(theta))*.021
				face(st,center,center+radial*.040-cross_dir,center+radial*.066,tint)
				face(st,center,center+radial*.066,center+radial*.040+cross_dir,tint.lightened(.18))
	st.generate_normals()
	return st.commit()

static func setup() -> void:
	if bark_mesh != null:
		return
	bark_mesh = CylinderMesh.new()
	bark_mesh.radial_segments = 20
	bark_mesh.rings = 5
	bark_mesh.top_radius = 0.075
	bark_mesh.bottom_radius = 0.16
	bark_mesh.height = 1.85
	cedar_mesh = leaves(true)
	leaf_mesh = leaves(false)
	grass_mesh = grasses()
	fern_mesh = ferns()
	slate_mesh = slates()
	bloom_mesh = blooms()
	shrub_mesh = flowering_shrubs()
	leaf_material = ShaderMaterial.new()
	leaf_material.shader = Leaf
	leaf_material.set_shader_parameter("wind",0.035)
	leaf_material.set_shader_parameter("camera_clearance",true)
	cedar_material=leaf_material.duplicate()
	cedar_material.set_shader_parameter("needle_pattern",true)
	cedar_material.set_shader_parameter("needle_mask",Botanical.needle_mask())
	grass_material = ShaderMaterial.new()
	grass_material.shader = Leaf
	grass_material.set_shader_parameter("wind",0.21)
	grass_material.set_shader_parameter("detail_distance",38.0)

static func set_motion_reduced(reduced:bool) -> void:
	setup()
	var amount:float=.28 if reduced else 1.0
	leaf_material.set_shader_parameter("motion_scale",amount)
	cedar_material.set_shader_parameter("motion_scale",amount)
	grass_material.set_shader_parameter("motion_scale",amount)

static func visual_for(game: Node3D,chunk: Node3D,id: Vector2i,width: int,draft: RefCounted=null,edited: bool=false) -> void:
	setup()
	var seed_text := "%d/%s/%d/%d" % [game.state.seed_value,game.state.occupied,id.x,id.y]
	var random := RandomNumberGenerator.new()
	random.seed = seed_text.hash()
	var stalks: Array[Transform3D] = []
	var crowns: Array[Transform3D] = []
	var needles: Array[Transform3D] = []
	var crown_colors: Array[Color] = []
	var needle_colors: Array[Color] = []
	var edits: bool = game.volume_window.has(id) if draft==null else edited
	var sample: RefCounted = game.coastal if draft==null else draft
	var coast_path: bool=game.headland_available and game.state.occupied=="overworld"
	var region:Array=Regions.profile(float(id.x*width)+width*.5,float(id.y*width)+width*.5,game.state.seed_value,game.state.occupied)
	var reserved:Dictionary=Recovery.chunk_candidate(game.state.seed_value,id) if not region.is_empty() and width==Recovery.CHUNK else {}
	var tree_count:=13 if region.is_empty() else clampi(roundi(13.0*float(region[2])),1,19)
	for index in range(tree_count):
		var x := float(id.x*width)+random.randf_range(0.5,width-0.5)
		var z := float(id.y*width)+random.randf_range(0.5,width-0.5)
		var p := Vector2(x,z)
		var y: float = game.ground(x,z)
		if not reserved.is_empty() and p.distance_to(Vector2(reserved.at))<2.3:continue
		if y < 0.87 or p.length()<10.8 or p.distance_to(Vector2(18,10))<4.9 or (p.x>8.0 and p.x<19.0 and absf(p.y-p.x*0.53)<2.65):
			continue
		if game.state.occupied=="overworld" and x<-9.0 and x>-31.0 and z<-5.0 and z>-16.9:
			continue
		if sin(x*0.11)*cos(z*0.12)<-0.65:
			continue
		var height := random.randf_range(0.82,2.0)
		var tilt := random.randf_range(-0.20,0.20)
		if not TerrainSuitability.at_site(game.state,x,z,y,true):continue
		var base := Vector3(x,y,z)
		var relay_clear: bool=is_instance_valid(game.stone_relay) and game.stone_relay.clearance(p)
		var path_clear:=coast_path and p.x>15.5 and p.x<29.0 and absf(p.y-(2.8+maxf(0.0,p.x-19.0)*.147))<1.55
		var shore_view:=coast_path and p.x>10.3 and p.x<26.0 and absf(p.y-(p.x*.15-.25))<2.15
		var optics_view: bool=game.lookout_available and p.x>41.5 and p.x<71.1 and absf(p.y-12.5)<2.05
		var lower_walk: bool=game.lookout_available and p.x>43. and p.x<67.0 and absf(p.y-(7.1+maxf(0.0,p.x-52.3)*.27))<1.95
		# Leave space for the camera behind the player on approach, not just a ray from the scope.
		var lookout_fork: bool=game.lookout_available and p.x>34.8 and p.x<46.5 and p.y>7.8 and p.y<16.1
		var bypass: bool=game.lookout_available and p.x>30.2 and p.x<40.4 and absf(p.y-6.95)<1.08
		var removed: bool = lookout_fork or bypass or relay_clear or path_clear or shore_view or optics_view or lower_walk or (edits and not TerrainSuitability.supported(sample,base))
		if not removed:
			stalks.append(Transform3D(Basis(Vector3.RIGHT,tilt).scaled_local(Vector3(height*0.88,height,height*0.88)),base+Vector3(0,height*0.88,0)))
		var evergreen := sin(x*0.21+z*0.18+float(index))>0.05
		if not region.is_empty():evergreen=Regions.roll(game.state.seed_value,roundi(x*10.0),roundi(z*10.0),91)<float(region[3])
		var variance := 0.5+0.5*sin(x*2.8+z*0.5)
		# Preserve every trunk and its collider; clear just the sightline under the crown.
		var lift := 0.0
		if game.state.occupied=="overworld" and p.x>10.5 and p.x<24.5 and p.y>0.7 and p.y<15.2:
			var path_distance := absf(p.y-(p.x*0.53+.1))
			lift=1.55*(1.0-smoothstep(2.4,6.2,path_distance))
			var foreground := (1.0-smoothstep(2.85,5.3,absf(p.x-18.0)))*smoothstep(0.7,2.1,p.y)*(1.0-smoothstep(8.2,11.0,p.y))
			lift=maxf(lift,2.72*foreground)
			if not stalks.is_empty() and not removed:
				var tr: Transform3D = stalks[-1]
				var extension := (tr.basis.y.normalized()*lift)/1.85
				tr.basis.y+=extension
				tr.origin+=extension*.925
				stalks[-1]=tr
		if evergreen and not removed:
			needles.append(Transform3D(Basis(Vector3.UP,index*0.43).scaled_local(Vector3(height*.78,height*1.35,height*.76)),base+Vector3(0,height*1.18+lift,0)))
			needle_colors.append(Color("#275b31").lerp(Color("#7b9b43"),variance*.75) if region.is_empty() else Color(str(region[4])).lerp(Color(str(region[5])),variance*.75))
		for lobe in range(3):
			var heading := lobe*TAU/3.0+index*0.35
			var depth := random.randf_range(0.77,1.20)*height
			if evergreen or removed:
				continue
			var where := base+Vector3(cos(heading)*height*0.52,height*(1.50+lobe*0.20)+lift,sin(heading)*height*0.49)
			var wings := Vector3(depth*1.52,depth*.76,depth*1.40)
			crowns.append(Transform3D(Basis(Vector3.UP,heading).scaled_local(wings),where))
			crown_colors.append(Color("#386839").lerp(Color("#91ad49"),variance) if region.is_empty() else Color(str(region[4])).lerp(Color(str(region[5])),variance))
	if not stalks.is_empty():
		var wood := Solid.body(chunk,"GroveTrunks")
		for tr in stalks:
			var axis := tr.basis.y*0.925
			Solid.trunk(wood,tr.origin-axis,tr.origin+axis,0.137*tr.basis.x.length())
	var review:bool=CoastReview.enabled and game.state.occupied=="overworld"
	batch(chunk,"GroveBark",bark_mesh,stalks,[],Art.surface(Color("#594035"),5.7,0.55),review)
	batch(chunk,"GroveCedar",cedar_mesh,needles,needle_colors,cedar_material,review)
	batch(chunk,"GroveBroadleaf",leaf_mesh,crowns,crown_colors,leaf_material,review)
	if not edits:
		ground_cover(game,chunk,id,width,random)
		if game.state.occupied=="overworld":
			coastal_details(game,chunk,id,width,seed_text)
			meadow_clusters(game,chunk,id,width,seed_text)

static func ground_cover(game: Node3D,chunk: Node3D,id: Vector2i,width: int,random: RandomNumberGenerator) -> void:
	var entries: Array[Transform3D] = []
	var colors: Array[Color] = []
	var region:Array=Regions.profile(float(id.x*width)+width*.5,float(id.y*width)+width*.5,game.state.seed_value,game.state.occupied)
	var count:=108
	if not region.is_empty() and str(region[1])=="desert":count=24
	elif not region.is_empty() and str(region[1])=="savanna":count=70
	for i in range(count):
		var x := float(id.x*width)+random.randf_range(0.24,width-0.24)
		var z := float(id.y*width)+random.randf_range(0.24,width-0.24)
		var height: float = game.ground(x,z)
		if game.state.occupied=="overworld" and x>-.22 and x<5.12 and z>2.90 and z<4.40: continue
		if height<0.61 or Vector2(x,z).length()<2.1 or Vector2(x-18.0,z-10.0).length()<2.2:
			continue
		if sin(x*0.72+sin(z*0.38))*cos(z*0.61-x*0.24)<-0.17:
			continue
		if x>-1.5 and x<16.8 and absf(z-(x*0.43+0.3))<0.85:
			continue
		var size := random.randf_range(0.55,1.27)
		var angle := random.randf_range(0.0,TAU)
		if not TerrainSuitability.at_site(game.state,x,z,height,false):continue
		entries.append(Transform3D(Basis(Vector3.UP,angle).scaled_local(Vector3.ONE*size),Vector3(x,height-0.014,z)))
		var shore := clampf(1.0-(height-0.65)*0.48,0,1)
		var shade := (0.25+shore*0.37)*random.randf_range(0.35,1.35)
		colors.append(Color("#628d32").lerp(Color("#d4cc74"),shade) if region.is_empty() else Color(str(region[4])).lerp(Color(str(region[5])),shade))
	batch(chunk,"GroveGroundCover",grass_mesh,entries,colors,grass_material,CoastReview.enabled and game.state.occupied=="overworld")
	if not CoastReview.enabled and game.state.occupied=="overworld" and "--shore-detail" in OS.get_cmdline_user_args() and not "--qa-no-shore-detail" in OS.get_cmdline_user_args(): GroundFinish.scatter(game,chunk,entries)
	if game.state.occupied=="overworld":
		# Reuse a deterministic subset of existing grass transforms, no new random stream or collision.
		var flowers:Array[Transform3D]=[]
		for tr in entries:
			var p:=Vector2(tr.origin.x,tr.origin.z)
			if sin(p.x*.75+p.y*.62)+.55*sin(p.x*3.17+p.y*2.71)>.85 and detail_clear(p,game.STARTER) and not game.state.terrain_build_protected(p):
				flowers.append(tr)
		if not flowers.is_empty():
			var bloom_shape:Mesh=CoastReview.meshes.get("Bloom",bloom_mesh) if CoastReview.enabled else bloom_mesh
			if bloom_shape!=null:
				var visual:=batch_one(chunk,"CoastalBlooms",bloom_shape,flowers,[],grass_material)
				visual.visibility_range_end=24.0
				visual.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func coastal_details(game:Node3D,chunk:Node3D,id:Vector2i,width:int,seed_text:String) -> void:
	# Separate seed stream: never alter tree locations, collision or existing grass.
	if Vector2(id*width+Vector2i(width/2,width/2)).length()>DETAIL_RADIUS+float(width):
		return
	var rng:=RandomNumberGenerator.new()
	rng.seed=(seed_text+"/coastal-art").hash()
	var plants:Array[Transform3D]=[]
	var tones:Array[Color]=[]
	var stones:Array[Transform3D]=[]
	for i in range(DETAIL_SAMPLES):
		var p:=Vector2(id*width)+Vector2(rng.randf_range(.5,width-.5),rng.randf_range(.5,width-.5))
		if game.state.occupied=="overworld" and p.x>-.22 and p.x<5.12 and p.y>2.90 and p.y<4.40: continue
		if not detail_clear(p,game.STARTER): continue
		var y:float=game.ground(p.x,p.y)
		if y<.72 or not TerrainSuitability.at_site(game.state,p.x,p.y,y,false): continue
		var slope:float=maxf(absf(game.ground(p.x+.30,p.y)-y),absf(game.ground(p.x,p.y+.30)-y))
		if slope>.18: continue
		var angle:float=rng.randf_range(0,TAU)
		var size:float=rng.randf_range(.55,1.0)
		var at:=Vector3(p.x,y-.025,p.y)
		var cluster:float=sin(p.x*.42+cos(p.y*.31))*cos(p.y*.39)
		if cluster>.02 and y>1.05:
			plants.append(Transform3D(Basis(Vector3.UP,angle).scaled_local(Vector3(size,size*.79,size)),at))
			tones.append(Color("#477e70").lerp(Color("#a2b779"),rng.randf_range(.12,.67)))
		else:
			stones.append(Transform3D(Basis(Vector3.UP,angle).scaled_local(Vector3(size*.72,size*.46,size*.83)),at))
	if CoastReview.enabled or not P02.batch(chunk,"CoastalFerns","fern",plants,Vector3(.80,.75,.80)):
		batch(chunk,"CoastalFerns",fern_mesh,plants,tones,grass_material,CoastReview.enabled)
	if CoastReview.enabled or not P02.batch(chunk,"CoastalShale","rock_shale",stones,Vector3(.60,.32,.60)):
		batch(chunk,"CoastalShale",slate_mesh,stones,[],Art.surface(Color("#657479"),4.4,.32),CoastReview.enabled)

# Independent local RNG, no changes to trees, resources or collision.
static func meadow_clusters(game:Node3D,chunk:Node3D,id:Vector2i,width:int,seed_text:String) -> void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=(seed_text+"/flower-meadow").hash()
	var shrubs:Array[Transform3D]=[]
	var grass:Array[Transform3D]=[]
	var tones:Array[Color]=[]
	for i in range(SHRUB_SAMPLES):
		var p:=Vector2(id*width)+Vector2(rng.randf_range(.5,width-.5),rng.randf_range(.5,width-.5))
		if game.state.occupied=="overworld" and p.x>-.22 and p.x<5.12 and p.y>2.90 and p.y<4.40: continue
		if not detail_clear(p,game.STARTER) or game.state.terrain_build_protected(p): continue
		if is_instance_valid(game.stone_relay) and game.stone_relay.clearance(p): continue
		if game.lookout_available and p.x>41.5 and p.x<71.1 and p.y>6.0 and p.y<15.5: continue
		if game.headland_available and p.x>9.0 and p.x<29.0 and p.y>1.0 and p.y<6.5: continue
		var y:float=game.ground(p.x,p.y)
		if y<.68 or not TerrainSuitability.at_site(game.state,p.x,p.y,y,false) or maxf(absf(game.ground(p.x+.3,p.y)-y),absf(game.ground(p.x,p.y+.3)-y))>.16: continue
		var patch:float=sin(p.x*.41+cos(p.y*.28))*cos(p.y*.34)
		var angle:float=rng.randf_range(0.0,TAU)
		var size:float=rng.randf_range(.8,1.45)
		var tr:=Transform3D(Basis(Vector3.UP,angle).scaled_local(Vector3.ONE*size),Vector3(p.x,y-.015,p.y))
		if patch>.32:
			shrubs.append(tr)
		elif patch>-.35:
			grass.append(tr)
			tones.append(Color("#62953b").lerp(Color("#d5c65b"),rng.randf_range(.1,.6)))
	if not shrubs.is_empty():
		var shrub:=batch_one(chunk,"CoastalFlowerShrubs",shrub_mesh,shrubs,[],grass_material)
		shrub.visibility_range_end=24.0
		shrub.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not grass.is_empty():
		var meadow:=batch_one(chunk,"CoastalMeadowTufts",grass_mesh,grass,tones,grass_material)
		meadow.visibility_range_end=24.0
		meadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func batch(root: Node3D,id: String,mesh: Mesh,entries: Array[Transform3D],colors: Array[Color],mat: Material,review:bool=false) -> void:
	if entries.is_empty(): return
	var tree:bool=id in ["GroveBroadleaf","GroveCedar"]
	if tree and not review:
		if P02.batch(root,id,"pine_crown" if id=="GroveCedar" else "oak_crown",entries,Vector3.ONE,true): return
	if id=="GroveGroundCover" and not review:
		if P02.ground_batch(root,id,entries,Vector3(.94,.96,.94)): return
	var far_mesh:Mesh=Botanical.mesh(id=="GroveCedar",false) if tree else mesh
	var far_colors:Array[Color]=[]
	if not tree: far_colors=colors
	var original:=batch_one(root,id,far_mesh,entries,far_colors,mat)
	if not tree and (not review or not CoastReview.BATCH_ASSET.has(id)): return
	var replacement:Mesh=Botanical.mesh(id=="GroveCedar") if tree else CoastReview.meshes.get(CoastReview.BATCH_ASSET[id])
	if replacement==null: return
	# Exact original transforms in both batches. Only visual range/mesh changes.
	var tones:Array[Color]=[]
	if not tree:
		for color in colors:
			tones.append(Color.WHITE.lerp(color,.16))
	var near_visual:=batch_one(root,id+("_Review" if review else "_Detail"),replacement,entries,tones,CoastReview.asset_material(mat,id))
	# Godot measures range from the batch AABB centre. Different asset bounds
	# must not introduce a gap or overlap at the LOD threshold.
	var common_bounds:=original.multimesh.get_aabb().merge(near_visual.multimesh.get_aabb()).grow(.65)
	original.multimesh.custom_aabb=common_bounds
	near_visual.multimesh.custom_aabb=common_bounds
	# Keep existing cheap geometry at distance. Actual popping still needs a native review.
	var switch_distance:float=CoastReview.near_range if review else 24.0
	original.visibility_range_begin=switch_distance
	near_visual.visibility_range_end=switch_distance
	if id in ["GroveGroundCover","CoastalFerns","CoastalShale"]:
		near_visual.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func batch_one(root:Node3D,id:String,mesh:Mesh,entries:Array[Transform3D],colors:Array[Color],mat:Material) -> MultiMeshInstance3D:
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = not colors.is_empty()
	m.mesh = mesh
	m.instance_count = entries.size()
	for i in range(entries.size()):
		m.set_instance_transform(i,entries[i])
		if m.use_colors:
			m.set_instance_color(i,colors[i])
	var visual := MultiMeshInstance3D.new()
	visual.name = id
	visual.multimesh = m
	visual.material_override = mat
	# Shader sway can exceed the rest mesh bounds; include its conservative envelope.
	m.custom_aabb=m.get_aabb().grow(.65)
	visual.extra_cull_margin=.20
	if id in ["GroveGroundCover","CoastalFerns"]:
		visual.visibility_range_end=38.0
	elif id=="CoastalShale":
		visual.visibility_range_end=55.0
	if id in ["GroveGroundCover","CoastalFerns","CoastalShale"]:
		visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(visual)
	return visual


static func production_clearance(at:Vector3,enabled:bool)->void:
	if leaf_material==null or cedar_material==null:return
	for mat in [leaf_material,cedar_material]:
		mat.set_shader_parameter("production_player",at)
		mat.set_shader_parameter("production_corridor",enabled)
