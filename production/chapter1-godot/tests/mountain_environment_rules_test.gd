extends SceneTree
const Habitat=preload("res://flora/terrain_suitability.gd")
const State=preload("res://state.gd")
const Land=preload("res://frontier/world_landforms.gd")
class RootFixture extends RefCounted:
	var gap:=false
	func density(p:Vector3)->float:
		return -.5 if gap and p.x>.2 else .5
func _initialize()->void:
	var failures:Array[String]=[]
	var fixture:=RootFixture.new()
	if not Habitat.supported(fixture,Vector3.ZERO):failures.append("solid root fixture")
	fixture.gap=true
	if Habitat.supported(fixture,Vector3.ZERO):failures.append("root over cavity")
	for starter:bool in [true,false]:
		if Habitat.allowed(10.0,.63,true,starter):failures.append("cliff tree")
		if Habitat.allowed(10.0,.81,false,starter):failures.append("cliff cover")
		if not Habitat.allowed(10.0,.25,true,starter):failures.append("gentle forest")
		if Habitat.allowed(300.0,.1,true,starter):failures.append("summit tree")
		if Habitat.allowed(300.0,.1,false,starter):failures.append("summit cover")
	var state:=State.new()
	state.start(54321)
	var steep:=0
	var valid:=0
	for z:int in range(-190,191,3):
		for x:int in range(-190,191,3):
			if Vector2(x,z).length()<82.0:continue
			var h:=state.height(x,z,"overworld")
			var grade:=Habitat.cell_grade(state,x,z)
			var tree:=Habitat.at_site(state,x+.5,z+.5,h,true)
			if h>1.0 and grade>.62:
				steep+=1
				if tree:failures.append("tree on rejected triangle")
			if tree:valid+=1
	if steep==0 or valid==0:failures.append("missing landscape diversity")
	print("MOUNTAIN_ENVIRONMENT ",JSON.stringify({"steep_samples":steep,"valid_tree_sites":valid,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
