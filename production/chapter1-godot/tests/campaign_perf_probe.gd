extends "res://chapter.gd"
var span_chunk: Array[float]=[]
var span_attach: Array[float]=[]
var span_edit: Array[float]=[]
var span_load: Array[float]=[]

func load_world() -> void:
	var began:=Time.get_ticks_usec()
	super.load_world()
	span_load.append(float(Time.get_ticks_usec()-began)*.001)

func create_chunk(id: Vector2i) -> void:
	var began:=Time.get_ticks_usec()
	super.create_chunk(id)
	span_chunk.append(float(Time.get_ticks_usec()-began)*.001)

func install_surface(id: Vector2i,mesh: ArrayMesh) -> void:
	var began:=Time.get_ticks_usec()
	super.install_surface(id,mesh)
	span_attach.append(float(Time.get_ticks_usec()-began)*.001)

func render_edits(x: int,z: int,changed_chunks: Variant=null) -> void:
	var began:=Time.get_ticks_usec()
	super.render_edits(x,z,changed_chunks)
	span_edit.append(float(Time.get_ticks_usec()-began)*.001)
