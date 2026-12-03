extends "res://tests/campaign_perf_probe.gd"
const Water=preload("res://tests/dig_water_probe.gd")
var per_edit: Array[Dictionary]=[]

func _ready() -> void:
	coastal=Water.new()
	super._ready()

func render_edits(x: int,z: int,changed_chunks: Variant=null) -> void:
	span_chunk.clear()
	span_attach.clear()
	var t:=Time.get_ticks_usec()
	super.render_edits(x,z,changed_chunks)
	var total:=float(Time.get_ticks_usec()-t)*.001
	var chunks_ms:=0.0
	var installed:=0.0
	for ms in span_chunk:
		chunks_ms+=ms
	for ms in span_attach:
		installed+=ms
	per_edit.append({"x":x,"z":z,"total_ms":total,"water_ms":coastal.rebuild_ms,"chunks_ms":chunks_ms,"install_ms":installed,
		"misc_ms":maxf(0.0,total-coastal.rebuild_ms-chunks_ms),"chunks":span_chunk.size(),"voxel_samples":state.world().volume.size(),"water_cells":coastal.flooded.size()})
