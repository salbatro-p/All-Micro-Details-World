extends SceneTree
const Hero=preload("res://wildlife/ecosystem/hero_visual.gd")
const LOD=preload("res://fauna_atlas/finish/lod_build.gd")
var failures:=0
func check(ok: bool,label: String) -> void:
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	for is_boar in [true,false]:
		var visual:=Hero.new()
		root.add_child(visual)
		var loaded:=visual.setup(is_boar)
		check(loaded,"candidate imported")
		if loaded:
			check(visual.clips.size()>=10,"ten animation names")
			check(visual.scale_factor>.3 and visual.scale_factor<3.0,"bounded scale")
			visual.animate(0.0,2)
			check(visual.active_clip==visual.clips.warn,"warning mapping")
			visual.animate(5.35,3)
			check(visual.active_clip==visual.clips.charge,"charge mapping")
			visual.animate(0.0,4)
			check(visual.active_clip==visual.clips.recover,"recovery mapping")
			visual.animate(4.25,5)
			check(visual.active_clip==visual.clips.flee,"flee mapping")
			var result:=LOD.apply_preview(visual.visual)
			check(not result.has("error"),"skin-preserving LOD candidate: "+str(result.get("error","")))
			print("P05 asset LOD report: ",result)
		visual.queue_free()
	print("P05 hero import/animation gate failures: ",failures)
	quit(1 if failures else 0)
