extends Node3D
const Kit=preload("res://art/p02/kit.gd")
@export var asset_id:String=""
func _ready()->void:
	if not Kit.attach(self,asset_id,Vector3.ZERO): push_error("P02 asset missing: "+asset_id)
