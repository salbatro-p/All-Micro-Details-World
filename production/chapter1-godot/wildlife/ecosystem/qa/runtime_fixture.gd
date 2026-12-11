extends Node3D
## QA-only flat physical fixture. Real gameplay adapter, no save files or campaign modification.
const State=preload("res://state.gd")
const SEA:=.15
const STARTER:Array=[]
var state:=State.new()
var chunks:Dictionary={}
var floor_y:=2.0
var water_enabled:=false
var soundscape:Node
var prefs:RefCounted
func ground(_x:float,_z:float)->float:
	return floor_y
func water_at(p:Vector3)->bool:
	return water_enabled and p.y<SEA and p.y>floor_y
func resource_foot(_i:int)->Vector3:
	return Vector3.ZERO
func configure(at:Vector2,height:float,wet:bool)->void:
	floor_y=height
	water_enabled=wet
	for child in get_children():
		if child is StaticBody3D:
			remove_child(child)
			child.queue_free()
	chunks.clear()
	var cell:=Vector2i((at/16.0).floor())
	for z:int in range(-5,6):
		for x:int in range(-5,6):chunks[cell+Vector2i(x,z)]=true
	var body:=StaticBody3D.new()
	body.collision_layer=1
	body.collision_mask=0
	var shape:=CollisionShape3D.new()
	var box:=BoxShape3D.new()
	box.size=Vector3(160,2,160)
	shape.shape=box
	body.add_child(shape)
	add_child(body)
	body.position=Vector3(at.x,height-1.0,at.y)
