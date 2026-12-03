extends "res://physics/coastal_flow.gd"
var rebuild_ms:=0.0

func rebuild(source: RefCounted,animate: bool) -> void:
	var t:=Time.get_ticks_usec()
	super.rebuild(source,animate)
	rebuild_ms=float(Time.get_ticks_usec()-t)*.001
