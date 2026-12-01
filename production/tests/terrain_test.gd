extends SceneTree
const Terrain=preload("res://terrain.gd")
var failures: int=0
func check(v:bool,m:String) -> void:
	if not v:
		printerr(m)
		failures+=1
func _initialize() -> void:
	var a=Terrain.new()
	var b=Terrain.new()
	a.configure(42)
	b.configure(42)
	check(a.mesh_vertices(Vector2i.ZERO)==b.mesh_vertices(Vector2i.ZERO),"determinism")
	check(not a.mesh_vertices(Vector2i.ZERO).is_empty(),"terrain mesh")
	var p:=Vector3(9, a.ground(9,9)-4,9)
	var r:Dictionary=a.edit(p,1.55,false,0)
	check(r.ok and r.removed>0,"excavation")
	if r.ok:
		check(a.edit(p,1.55,false,r.stock).ok==false,"repeat unchanged")
		check(b.restore(a.serialize()),"restore")
		check(a.mesh_vertices(Vector2i.ZERO)==b.mesh_vertices(Vector2i.ZERO),"saved geometry")
	check(not a.edit(Vector3(0,5,0),1.55,false,0).ok,"protected spawn")
	a.free()
	b.free()
	print("Native terrain checks; failures: ",failures)
	quit(1 if failures else 0)
