extends Node3D
## Original botanical art: curved leaf blades, layered painterly surfaces and species variation.
const Art=preload("res://presentation/art.gd")
const Leaf=preload("res://flora/leaf_mesh.gd")
const Baker=preload("res://flora/mesh_baker.gd")
var materials: Dictionary = {}
var geometry: Node3D
var last_key := ""

func material(c: Color) -> Material:
	if not materials.has(c):
		materials[c] = Art.surface(c,15.0,.19,0.0)
	return materials[c]

func ellipsoid(parent: Node3D, at: Vector3, extent: Vector3, c: Color, angle: float = 0.0) -> void:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 24
	mesh.rings = 12
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.scale = extent
	n.position = at
	n.rotation.y = angle
	n.material_override = material(c)
	parent.add_child(n)

func branch(parent: Node3D, a: Vector3, b: Vector3, width: float, c: Color) -> void:
	var diff := b - a
	if diff.length() < 0.001:
		return
	var mesh := CylinderMesh.new()
	mesh.height = diff.length()
	mesh.top_radius = width * 0.55
	mesh.bottom_radius = width
	mesh.radial_segments = 8
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.position = (a + b) * 0.5
	n.quaternion = Quaternion(Vector3.UP, diff.normalized())
	n.material_override = material(c)
	parent.add_child(n)

func build_species(d: Dictionary, stage: int) -> void:
	var key := "%s:%d" % [d.id, stage]
	if key == last_key:
		return
	last_key = key
	if is_instance_valid(geometry):
		remove_child(geometry)
		geometry.queue_free()
	geometry = Node3D.new()
	add_child(geometry)
	var soil := Color("#493c35")
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash(str(d.id))
	var green := Color("#648858").lerp(Color("#9bb56b"),rng.randf_range(.05,.46))
	var accent := Color(d.accent)
	var bark := Color("#75614d")
	ellipsoid(geometry, Vector3(0,-0.1,0), Vector3(1.5,0.22,1.5), soil)
	if stage < 0:
		return
	if stage == 0:
		ellipsoid(geometry, Vector3(0,0.06,0), Vector3(0.10,0.07,0.13), accent)
		return
	var growth: float = [0.0, 0.34, 0.63, 0.85, 1.0][clampi(stage,0,4)]
	var form: String = d.form
	var height := 0.85 * growth
	if form in ["broadleaf","birch","conifer","palm"]:
		height = 2.0 * growth
	elif form in ["rosette","root","vine"]:
		height = 0.34 * growth
	var ready := stage == 4
	if str(d.id) in ["carrot","tomato","wheat","corn","strawberry","white_pine","cedar","date_palm","banana","lettuce","head_lettuce"]:
		hero(d,growth,ready,green,accent,bark)
		return
	if form == "conifer":
		branch(geometry,Vector3.ZERO,Vector3.UP*height,0.07*growth,bark)
		for i: int in range(5):
			var y := height * (0.28 + float(i)*0.15)
			var cone := CylinderMesh.new()
			cone.height = height*0.4
			cone.bottom_radius = (0.52 - float(i)*0.08)*growth
			cone.top_radius = 0.0
			cone.radial_segments = 10
			var n := MeshInstance3D.new()
			n.mesh = cone
			n.position.y = y
			n.material_override = material(green.darkened(float(i)*0.05))
			geometry.add_child(n)
		return
	if form in ["broadleaf","birch","palm"]:
		branch(geometry,Vector3.ZERO,Vector3.UP*height,0.09*growth,Color("#d9c9aa") if form=="birch" else bark)
		for i: int in range(7):
			var theta := float(i)*2.39996
			var tip := Vector3(cos(theta)*0.57,height*(0.69+0.04*float(i)),sin(theta)*0.57)
			branch(geometry,Vector3.UP*height*0.48,tip,0.035*growth,bark)
			ellipsoid(geometry,tip,Vector3(0.8,0.12,0.25)*growth if form=="palm" else Vector3(0.65,0.46,0.63)*growth,green.lightened(float(i%3)*0.08),theta)
			if ready and d.category=="orchard":
				ellipsoid(geometry,tip-Vector3.UP*0.17,Vector3(0.16,0.18,0.16),accent)
		return
	var leaves:=SurfaceTool.new()
	leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := 10 if stage >= 3 else 5
	for i: int in range(count):
		var theta := float(i)*2.39996
		var spread := 0.38*growth
		var tip := Vector3(cos(theta)*spread,height*(0.65+float(i%3)*0.12),sin(theta)*spread)
		if form in ["grass","allium","fern"]:
			tip.y = height*(0.95+float(i%3)*0.15)
			spread *= 0.5
		branch(geometry,Vector3.ZERO,tip,0.016*growth,green.darkened(0.14))
		var leaf := Vector3(0.42,0.07,0.19)*growth
		if form in ["grass","allium","fern"]:
			leaf = Vector3(0.07,0.47,0.11)*growth
		elif form == "rosette":
			leaf = Vector3(0.48,0.12,0.30)*growth
		for j: int in range(3 if stage>=3 else 2):
			var yaw:=theta+float(j-1)*.64
			var end:=tip+Vector3(cos(yaw)*leaf.x,leaf.y*.5,sin(yaw)*leaf.x)
			if form in ["grass","allium","fern"]:
				end=tip+Vector3(cos(yaw)*.16,leaf.y,sin(yaw)*.16)
			Leaf.blade(leaves,tip,end,maxf(.025,leaf.z*.48),green.lightened(float((i+j)%3)*.08),.22 if form in ["root","herb","fern"] else .04)
		if ready and form in ["fruiting","pod","shrub","vine","grass","flowerhead"]:
			var fruit_size := Vector3(0.16,0.16,0.16)
			if form=="pod":
				fruit_size=Vector3(0.10,0.30,0.09)
			elif form=="vine":
				fruit_size=Vector3(0.33,0.23,0.28)
				tip.y=0.13
			elif form=="flowerhead":
				fruit_size=Vector3(0.34,0.22,0.34)
			ellipsoid(geometry,tip+Vector3.UP*0.07,fruit_size,accent,theta)
	Leaf.finish(leaves,geometry)
	if ready and form in ["root","allium"]:
		ellipsoid(geometry,Vector3(0,0.015,0),Vector3(0.24,0.15,0.24),accent)

func show_species(d: Dictionary, stage: int) -> void:
	var key: String="%s:%d"%[d.id,stage]
	if key==last_key: return
	if Baker.cache.has(key):
		if is_instance_valid(geometry):
			remove_child(geometry)
			geometry.queue_free()
		geometry=Node3D.new()
		add_child(geometry)
		last_key=key
	else:
		build_species(d,stage)
		var baked: ArrayMesh=Baker.bake(geometry)
		Baker.remember(key,baked)
		for c: Node in geometry.get_children():
			geometry.remove_child(c)
			c.queue_free()
	var model:=MeshInstance3D.new()
	model.mesh=Baker.cache[key]
	model.extra_cull_margin=.35
	geometry.add_child(model)

func hero(d: Dictionary, g: float, ready: bool, green: Color, accent: Color, bark: Color) -> void:
	var id: String=d.id
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	match id:
		"carrot":
			for i: int in range(7):
				var theta:=float(i)*2.39996
				var end:=Vector3(cos(theta)*.19,.39+float(i%3)*.04,sin(theta)*.19)*g
				branch(geometry,Vector3.ZERO,end,.009*g,green)
				for j: int in range(1,6):
					var at:=end*float(j)/6.0
					for side: float in [-1.0,1.0]:
						var tip:=at+Vector3(cos(theta+side*1.2)*.11,.07,sin(theta+side*1.2)*.11)*g
						Leaf.blade(st,at,tip,.018*g,green.lightened(.08),.3)
			if ready: ellipsoid(geometry,Vector3(0,.015,0),Vector3(.15,.07,.15),accent)
		"tomato":
			var h:=.85*g
			branch(geometry,Vector3.ZERO,Vector3.UP*h,.023*g,green)
			for i: int in range(8):
				var angle:=float(i)*2.39996
				var at:=Vector3.UP*h*(.22+.075*float(i))
				var tip:=at+Vector3(cos(angle)*.28,.1,sin(angle)*.28)*g
				branch(geometry,at,tip,.011*g,green)
				for j: int in range(5):
					var yaw:=angle+float(j-2)*.48
					Leaf.blade(st,at.lerp(tip,.5),tip+Vector3(cos(yaw)*.15,.03,sin(yaw)*.15)*g,.055*g,green,.25)
				if ready and i%2==0:
					for k: int in range(3):
						var fruit:=tip+Vector3(cos(float(k)*2.1)*.09,-.09,sin(float(k)*2.1)*.09)*g
						branch(geometry,tip,fruit,.008,green)
						ellipsoid(geometry,fruit,Vector3(.145,.13,.15)*g,accent)
						for j: int in range(5):
							var a:=float(j)*TAU/5.0
							Leaf.blade(st,fruit+Vector3.UP*.06,fruit+Vector3(cos(a)*.06,.055,sin(a)*.06),.014,green,0.0)
		"wheat","corn":
			var maize:=id=="corn"
			var n:=3 if maize else 9
			for i: int in range(n):
				var theta:=float(i)*2.39996
				var base:=Vector3(cos(theta)*.14,0,sin(theta)*.14)*g
				var h: float=(1.35 if maize else .72)*g*(.9+.04*float(i%3))
				branch(geometry,base,base+Vector3.UP*h,(.026 if maize else .008)*g,green)
				for j: int in range(5 if maize else 3):
					var at:=base+Vector3.UP*h*(.2+float(j)*.12)
					var a:=theta+float(j)*PI
					Leaf.blade(st,at,at+Vector3(cos(a)*.40,.15,sin(a)*.40)*g,(.075 if maize else .018)*g,green,0.0)
				if ready:
					if maize:
						var ear:=base+Vector3(.055,h*.64,0)
						ellipsoid(geometry,ear,Vector3(.10,.32,.10)*g,accent)
						for k: int in range(6):
							Leaf.blade(st,ear-Vector3.UP*.14*g,ear+Vector3(cos(float(k))*.08,.16,sin(float(k))*.08)*g,.025*g,green,0.0)
					else:
						for k: int in range(6):
							for side: float in [-1.0,1.0]:
								var grain:=base+Vector3(side*.026,h-.12*g+float(k)*.026*g,0)
								ellipsoid(geometry,grain,Vector3(.05,.07,.045)*g,accent,theta)
		"strawberry":
			for i: int in range(8):
				var theta:=float(i)*2.39996
				var tip:=Vector3(cos(theta)*.22,.20,sin(theta)*.22)*g
				branch(geometry,Vector3.ZERO,tip,.009*g,green)
				for j: int in range(3):
					var a:=theta+float(j-1)*.92
					Leaf.blade(st,tip,tip+Vector3(cos(a)*.18,.04,sin(a)*.18)*g,.065*g,green,.28)
				if ready and i%2==0:
					var fruit:=Vector3(tip.x*1.3,.09*g,tip.z*1.3)
					branch(geometry,tip,fruit,.008,green)
					ellipsoid(geometry,fruit,Vector3(.12,.16,.12)*g,accent)
					for j: int in range(12):
						var a:=float(j)*2.39996
						ellipsoid(geometry,fruit+Vector3(cos(a)*.052,sin(float(j))*.05,sin(a)*.052)*g,Vector3.ONE*.011*g,Color("#e1bc73"))
		"lettuce","head_lettuce":
			for i: int in range(24):
				var a:=float(i)*2.39996
				var r: float=(.12+.24*float(i%6)/5.0)*g
				Leaf.blade(st,Vector3.UP*.025,Vector3(cos(a)*r,.13+float(i%4)*.035,sin(a)*r)*g,.11*g,green.lightened(float(i%5)*.035),.22)
		"white_pine","cedar":
			var cedar:=id=="cedar"
			var h:=2.0*g
			branch(geometry,Vector3.ZERO,Vector3.UP*h,.085*g,bark)
			for i: int in range(6):
				var y:=h*(.27+float(i)*.105)
				var r: float=(.70-float(i)*.09)*g
				for j: int in range(5):
					var a:=float(j)*TAU/5.0+float(i)*.55
					var start:=Vector3.UP*y
					var tip:=start+Vector3(cos(a)*r,.04 if cedar else .14,sin(a)*r)
					branch(geometry,start,tip,.025*g,bark)
					for k: int in range(4):
						var at:=start.lerp(tip,.25+float(k)*.18)
						for side: float in [-1.0,1.0]:
							var a2:=a+side*.75
							var end:=at+Vector3(cos(a2)*.19,.06,sin(a2)*.19)*g
							branch(geometry,at,end,.008*g,bark)
							for needle: int in range(5):
								var origin:=at.lerp(end,float(needle+1)/5.0)
								Leaf.blade(st,origin,origin+Vector3(cos(a2+float(needle)*.6)*.095,.08,sin(a2+float(needle)*.6)*.095)*g,.016*g,green,0.0)
		"date_palm","banana":
			var palm:=id=="date_palm"
			var h: float=(1.7 if palm else 1.1)*g
			branch(geometry,Vector3.ZERO,Vector3.UP*h,(.10 if palm else .14)*g,bark if palm else green)
			for i: int in range(10):
				var a:=float(i)*2.39996
				var at:=Vector3.UP*h*(.91+float(i%3)*.04)
				var tip:=at+Vector3(cos(a)*.75,-.22 if palm else .18,sin(a)*.75)*g
				if palm:
					branch(geometry,at,tip,.012*g,green)
					for j: int in range(1,9):
						var start:=at.lerp(tip,float(j)/9.0)
						for side: float in [-1.0,1.0]:
							Leaf.blade(st,start,start+Vector3(cos(a+side*1.05)*.20,-.08,sin(a+side*1.05)*.20)*g,.027*g,green,0.0)
				else:
					Leaf.blade(st,at,tip,.20*g,green,.15)
			if ready:
				for i: int in range(12):
					var a:=float(i)*2.39996
					var at:=Vector3(cos(a)*.12,h*.83-float(i%4)*.055,sin(a)*.12)*Vector3(g,1,g)
					ellipsoid(geometry,at,Vector3(.055,.10,.055)*g if palm else Vector3(.09,.24,.09)*g,accent,a)
	Leaf.finish(st,geometry)
