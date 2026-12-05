extends RefCounted
## Original source-authored foliage: curved leaves, branching boughs, open silhouettes.
## Shared immutable meshes; no placement RNG, collision or resource changes.
static var cache:Dictionary={}

static func vertex(st:SurfaceTool,p:Vector3,normal:Vector3,color:Color,uv:Vector2=Vector2(-1,-1)) -> void:
	st.set_uv(uv)
	st.set_normal(normal.normalized())
	st.set_color(color)
	st.add_vertex(p)

static func leaf(st:SurfaceTool,at:Vector3,axis:Vector3,normal:Vector3,length_value:float,width:float,tint:Color) -> void:
	var along:=axis.normalized()
	var across:=along.cross(normal).normalized()*width
	var n:=across.cross(along).normalized()
	var base:=at-along*length_value*.45
	var tip:=at+along*length_value*.55
	var center:=at+n*width*.24
	var left:=at+across
	var right:=at-across
	for triangle in [[base,left,center],[left,tip,center],[tip,right,center],[right,base,center]]:
		for p:Vector3 in triangle:
			vertex(st,p,n+(p-at)*2.0,tint.lightened(.06) if p==center else tint)

static func branch(st:SurfaceTool,a:Vector3,b:Vector3,radius:float) -> void:
	var along:Vector3=(b-a).normalized()
	var u:=along.cross(Vector3.FORWARD).normalized()
	var v:=along.cross(u).normalized()
	for i in range(7):
		var theta:float=float(i)*TAU/7.0
		var next:float=float(i+1)*TAU/7.0
		var n0:=u*cos(theta)+v*sin(theta)
		var n1:=u*cos(next)+v*sin(next)
		var points:=[a+n0*radius,b+n0*radius*.35,b+n1*radius*.35,a+n1*radius]
		for j in [0,1,2,0,2,3]:
			vertex(st,points[j],n0 if j<2 else n1,Color("#67523b"))

static func needle_spray(st:SurfaceTool,at:Vector3,axis:Vector3,outward:Vector3,length_value:float,width:float,tint:Color) -> void:
	var along:=axis.normalized()
	var side:=along.cross(outward).normalized()
	var normal:=side.cross(along).normalized()
	var foot:=at-along*length_value*.48
	var tip:=at+along*length_value*.52
	var middle:=at+normal*.012
	var points:=[foot-side*width,foot+side*width,middle+side*width,middle-side*width,tip+side*width,tip-side*width]
	var uvs:=[Vector2(0,0),Vector2(1,0),Vector2(1,.5),Vector2(0,.5),Vector2(1,1),Vector2(0,1)]
	for i in [0,1,2,0,2,3,3,2,4,3,4,5]: vertex(st,points[i],normal,tint,uvs[i])

static func needle_mask() -> Texture2D:
	if cache.has("needle-mask"): return cache["needle-mask"]
	# Original analytic twig art, baked once; no per-fragment trigonometry.
	var image:=Image.create(128,256,false,Image.FORMAT_RG8)
	for y in range(256):
		var v:float=(float(y)+.5)/256.0
		var taper:float=pow(maxf(0.0,sin(v*PI)),.42)
		for x in range(128):
			var u:float=(float(x)+.5)/128.0
			var across:float=absf(u-.5)/maxf(.025,.48*taper)
			var diagonal:float=fposmod(v*12.0-across*.56,1.0)
			var needle:float=(1.0-smoothstep(.085,.20,absf(diagonal-.5)))*(1.0-smoothstep(.78,1.0,across))
			var stem:float=1.0-smoothstep(.009,.021,absf(u-.5))
			var silhouette:float=1.0-smoothstep(.78,1.0,across)
			image.set_pixel(x,y,Color(maxf(needle,stem*.8),silhouette,0,1))
	image.generate_mipmaps()
	var texture:=ImageTexture.create_from_image(image)
	cache["needle-mask"]=texture
	return texture

static func mesh(evergreen:bool,detailed:bool=true) -> ArrayMesh:
	var key:=str(evergreen)+"/"+str(detailed)
	if cache.has(key): return cache[key]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng:=RandomNumberGenerator.new()
	rng.seed=716223 if evergreen else 516187
	if evergreen:
		# Original clustered needle sprays, alpha-cut from analytic twig shapes.
		# No solid cones or opaque foliage balloons; the branching crown has real depth.
		branch(st,Vector3(0,-.14,0),Vector3(.08,2.14,0),.035)
		for cluster in range(10):
			var t:float=float(cluster)/9.0
			var angle:float=float(cluster)*2.39996
			var reach:float=.17*(1.0-t*.48)
			var center:=Vector3(cos(angle)*reach+.08*t*t,.22+t*1.65+.035*sin(cluster*2.1),sin(angle)*reach*.83)
			branch(st,Vector3(0,.05+t*1.5,0),center,.016*(1.0-t*.65))
			var count:int=90 if detailed else 36
			for j in range(count):
				var h:float=1.0-2.0*(float(j)+.5)/float(count)
				var phi:float=float(j)*2.39996+angle
				var radial:float=sqrt(1.0-h*h)
				var outward:=Vector3(cos(phi)*radial,h,sin(phi)*radial)
				var spread:float=.31*pow(1.0-t*.90,.60)+.02
				var at:Vector3=center+outward*Vector3(spread,spread*.85,spread*.88)
				var along:Vector3=(Vector3.UP*.8+Vector3(cos(phi),rng.randf_range(-.1,.3),sin(phi))*.55).normalized()
				var tint:=Color("#294e38").lerp(Color("#63864c"),rng.randf_range(.12,.66))
				needle_spray(st,at,along,(outward+Vector3.UP*.3).normalized(),rng.randf_range(.22,.31)*(1.0 if detailed else 1.35),rng.randf_range(.075,.11)*(1.0 if detailed else 1.30),tint)
	else:
		var clusters:=7
		for cluster in range(clusters):
			var angle:float=float(cluster)*2.39996
			var center:=Vector3(cos(angle)*.30,.06+.18*sin(angle*1.7),sin(angle)*.28)
			branch(st,Vector3(0,-.39,0),center,.025)
			var count:int=94 if detailed else 16
			for i in range(count):
				# Even shell with a small inner population: volume and irregular leaf tips.
				var h:float=1.0-2.0*(float(i)+.5)/float(count)
				var a:float=float(i)*2.39996+angle
				var r:float=sqrt(1.0-h*h)
				var outward:=Vector3(cos(a)*r,h,sin(a)*r)
				var layer:float=.62 if i%7==0 else 1.0
				var at:Vector3=center+outward*Vector3(.32,.25,.30)*layer
				var axis:=Vector3(cos(a+.5),rng.randf_range(-.35,.4),sin(a+.5))
				var tint:=Color("#294c2c").lerp(Color("#8ba548"),rng.randf_range(.05,.72)+maxf(0.0,h)*.15)
				leaf(st,at,axis,(outward+Vector3.UP*1.2).normalized(),rng.randf_range(.10,.17)*(1.0 if detailed else 1.8),rng.randf_range(.027,.052)*(1.0 if detailed else 1.7),tint)
	st.index()
	var result:=st.commit()
	cache[key]=result
	return result
