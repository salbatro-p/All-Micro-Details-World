extends Node3D
## Reusable temporary track markers. Stylized cues, not anatomical casts.
const CAPACITY:=48
const TTL:=30.0
var slots: Array[MeshInstance3D]=[]
var expiry: Array[float]=[]
var cursor:=0
var clock:=0.0
func _ready() -> void:
	var mesh:=QuadMesh.new()
	mesh.size=Vector2(.13,.25)
	var material:=StandardMaterial3D.new()
	material.albedo_color=Color("#44382d")
	material.roughness=1.0
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	mesh.material=material
	for i in range(CAPACITY):
		var mark:=MeshInstance3D.new()
		mark.mesh=mesh
		mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mark.visible=false
		add_child(mark)
		slots.append(mark)
		expiry.append(0.0)
func reset() -> void:
	for i in range(slots.size()):
		slots[i].visible=false
		expiry[i]=0.0
	cursor=0
	clock=0.0
func advance(dt: float) -> void:
	clock+=dt
	for i in range(slots.size()):
		if slots[i].visible and expiry[i]<=clock: slots[i].visible=false
func emit_track(point: Vector3,heading: Vector3,normal: Vector3,scale_hint: float) -> void:
	if slots.is_empty() or normal.y<0.65: return
	var forward:=heading.slide(normal).normalized()
	if forward.length_squared()<0.01: return
	var right:=forward.cross(normal).normalized()
	var mark:=slots[cursor]
	mark.global_transform=Transform3D(Basis(right,forward,normal).scaled(Vector3.ONE*scale_hint),point+normal*0.018)
	mark.visible=true
	expiry[cursor]=clock+TTL
	cursor=(cursor+1)%slots.size()
