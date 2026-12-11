extends SceneTree
const LOD=preload("res://wildlife/ecosystem/authored_lod.gd")
func _initialize() -> void:
	var failures: Array[String]=[]
	if LOD.select_level(18.0,0)!=0: failures.append("near")
	if LOD.select_level(21.0,0)!=1: failures.append("mid")
	if LOD.select_level(18.0,1)!=1: failures.append("hysteresis")
	if LOD.select_level(37.0,1)!=2: failures.append("far")
	if LOD.select_level(34.0,2)!=2: failures.append("far hysteresis")
	if LOD.select_level(12.0,2)!=0: failures.append("return near")
	print("P05 authored LOD rules failures: ",failures)
	quit(1 if not failures.is_empty() else 0)
