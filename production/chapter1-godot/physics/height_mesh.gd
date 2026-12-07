extends RefCounted
## Reuse the exact height function; one evaluation per lattice point plus normal stencil.
# Exact same triangles and arithmetic as the original four-corner sample.
# Only evaluate the corner actually used by the selected triangle.
static func sample_ground(state: RefCounted,x: float,z: float) -> float:
	var ix:=floori(x)
	var iz:=floori(z)
	var fx:=x-ix
	var fz:=z-iz
	var world: String=state.occupied
	var b: float=state.height(ix+1,iz,world)
	var c: float=state.height(ix,iz+1,world)
	if fx+fz<=1.0:
		var a: float=state.height(ix,iz,world)
		return a+fx*(b-a)+fz*(c-a)
	var d: float=state.height(ix+1,iz+1,world)
	return d+(1.0-fx)*(c-d)+(1.0-fz)*(b-d)

static func build(state: RefCounted,start: Vector2i,width: int) -> ArrayMesh:
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,build_arrays(state,start,width))
	return mesh

static func build_arrays(state: RefCounted,start: Vector2i,width: int) -> Array:
	var stride:=width+3
	var samples:=PackedFloat64Array()
	samples.resize(stride*stride)
	var world: String=state.occupied
	for z in range(stride):
		for x in range(stride):
			samples[z*stride+x]=state.height(start.x+x-1,start.y+z-1,world)
	var span:=width+1
	var vertices:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var colors:=PackedColorArray()
	vertices.resize(span*span)
	normals.resize(span*span)
	colors.resize(span*span)
	var soil:=Color("#2f554c")
	var hill:=Color("#728964")
	var sand:=Color("#9c9174")
	for z in range(span):
		for x in range(span):
			var p: int=(z+1)*stride+x+1
			var id: int=z*span+x
			var at:=Vector3(start.x+x,samples[p],start.y+z)
			vertices[id]=at
			normals[id]=Vector3(samples[p-1]-samples[p+1],2.,samples[p-stride]-samples[p+stride]).normalized()
			var tint:=soil.lerp(hill,clampf((at.y-1.0)/7.0,0,1))
			if at.y<1.1:
				tint=sand.lerp(tint,clampf(at.y-.1,0,1))
			colors[id]=tint.darkened(.045*(1.+sin(at.x*.56+at.z*.71)))
	var indices:=PackedInt32Array()
	indices.resize(width*width*6)
	var i:=0
	for z in range(width):
		for x in range(width):
			var a:=z*span+x
			var c:=a+span
			indices[i]=a
			indices[i+1]=a+1
			indices[i+2]=c
			indices[i+3]=a+1
			indices[i+4]=c+1
			indices[i+5]=c
			i+=6
	var arrays: Array=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_INDEX]=indices
	return arrays
