extends RefCounted
## Original meter-scale rigid art shells for the existing contact-safe articulated avatar.
## No skinning, imported likeness, bone retargeting or gameplay transforms.
const Art=preload("res://presentation/art.gd")
const SIDES:=16
const PROFILES:Dictionary={"jacket":[[-0.01,0.225,0.165,0.014],[0.04,0.242,0.175,0.012],[0.105,0.253,0.187,0.008],[0.12,0.247,0.176,0.008],[0.155,0.26,0.19,0.005],[0.21,0.276,0.194,0.004],[0.23,0.268,0.182,0.004],[0.27,0.287,0.197,0.004],[0.33,0.292,0.196,0.006],[0.35,0.28,0.184,0.007],[0.39,0.29,0.19,0.009],[0.45,0.263,0.174,0.012],[0.51,0.187,0.135,0.022],[0.55,0.12,0.105,0.022]],"upper_sleeve":[[-0.33,0.071,0.074,0],[-0.27,0.079,0.08,0],[-0.25,0.072,0.075,0],[-0.205,0.085,0.086,0],[-0.16,0.081,0.082,0],[-0.14,0.075,0.078,0],[-0.095,0.092,0.089,0],[-0.045,0.095,0.091,0],[0.01,0.085,0.082,0],[0.04,0.061,0.061,0]],"lower_sleeve":[[-0.276,0.06,0.061,0],[-0.24,0.069,0.071,0],[-0.216,0.065,0.068,0],[-0.155,0.076,0.077,0],[-0.1,0.072,0.074,0],[-0.08,0.068,0.068,0],[-0.035,0.078,0.079,0],[0.025,0.068,0.069,0]],"thigh":[[-0.438,0.084,0.086,0.007],[-0.39,0.098,0.105,0.007],[-0.33,0.106,0.105,0.008],[-0.26,0.114,0.121,0.003],[-0.15,0.117,0.119,0.002],[-0.05,0.112,0.116,0],[0.045,0.103,0.107,0]],"shin":[[-0.426,0.071,0.071,0.006],[-0.37,0.079,0.081,0.005],[-0.3,0.084,0.083,0.007],[-0.22,0.095,0.096,0.007],[-0.13,0.102,0.105,0.006],[-0.06,0.097,0.097,0.006],[0.035,0.088,0.087,0.004]],"shoe":[[-0.073,0.101,0.155,-0.074],[-0.047,0.112,0.162,-0.076],[-0.02,0.111,0.159,-0.076],[0.02,0.102,0.143,-0.06],[0.055,0.079,0.103,-0.019],[0.077,0.07,0.079,0.008]],"sole":[[-0.074,0.102,0.154,-0.075],[-0.055,0.112,0.164,-0.075],[-0.035,0.114,0.164,-0.075],[-0.023,0.109,0.16,-0.075]],"head":[[-0.18,0.057,0.062,-0.01],[-0.15,0.083,0.086,-0.015],[-0.11,0.112,0.112,-0.013],[-0.045,0.128,0.132,-0.004],[0.035,0.132,0.131,0.005],[0.105,0.115,0.115,0.01],[0.157,0.082,0.084,0.014],[0.18,0.043,0.055,0.016]],"hair":[[0.038,0.131,0.128,0.022],[0.08,0.14,0.14,0.014],[0.125,0.139,0.136,0.015],[0.17,0.105,0.105,0.025],[0.195,0.059,0.074,0.026],[0.207,0.028,0.041,0.022]],"pack":[[0.012,0.13,0.07,0.302],[0.05,0.192,0.104,0.323],[0.13,0.214,0.128,0.322],[0.26,0.22,0.13,0.322],[0.38,0.202,0.117,0.316],[0.45,0.175,0.09,0.295],[0.5,0.105,0.055,0.27]],"shirt":[[0.06,0.065,0.035,-0.17],[0.19,0.088,0.045,-0.166],[0.32,0.092,0.043,-0.174],[0.45,0.084,0.035,-0.15],[0.52,0.069,0.025,-0.1]]}
static var cache:Dictionary={}

static func point(row:Array,i:int) -> Vector3:
	var angle:=TAU*float(i%SIDES)/float(SIDES)
	return Vector3(sin(angle)*float(row[1]),float(row[0]),-cos(angle)*float(row[2])+float(row[3]))

static func tri(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,outward:Vector3) -> void:
	# Godot uses clockwise front faces.
	st.add_vertex(a)
	if (c-a).cross(b-a).dot(outward)<0.0:
		st.add_vertex(c)
		st.add_vertex(b)
	else:
		st.add_vertex(b)
		st.add_vertex(c)

static func shape(id:String) -> ArrayMesh:
	if cache.has(id): return cache[id]
	var rows:Array=PROFILES[id]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for layer in range(rows.size()-1):
		for i in range(SIDES):
			var a:=point(rows[layer],i)
			var b:=point(rows[layer],i+1)
			var c:=point(rows[layer+1],i+1)
			var d:=point(rows[layer+1],i)
			var angle:=TAU*(float(i)+.5)/float(SIDES)
			var outward:=Vector3(sin(angle),0,-cos(angle))
			tri(st,a,b,c,outward)
			tri(st,a,c,d,outward)
	for i in range(SIDES):
		var low:Array=rows[0]
		var high:Array=rows[-1]
		tri(st,Vector3(0,low[0],low[3]),point(low,i),point(low,i+1),Vector3.DOWN)
		tri(st,Vector3(0,high[0],high[3]),point(high,i),point(high,i+1),Vector3.UP)
	st.generate_normals()
	var mesh:=st.commit()
	cache[id]=mesh
	return mesh

static func part(parent:Node3D,id:String,at:Vector3,tint:String,brush:float=12.0) -> MeshInstance3D:
	var result:=Art.attach(parent,shape(id),at,Vector3.ONE,Art.character_surface(Color(tint),brush))
	result.name=id.capitalize().replace(" ","")
	return result
