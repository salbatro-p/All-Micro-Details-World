extends SceneTree
const Catalog=preload("res://discovery/catalog.gd")
const State=preload("res://state.gd")
const UI=preload("res://presentation/discovery_atlas.gd")
const Guide=preload("res://discovery/field_guide.gd")
const StudioMaterials=preload("res://presentation/discovery_studio_materials.gd")
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var failures:Array[String]=[]
	var c:=Catalog.new()
	var state:=State.new()
	state.start(54321)
	if c.entries.size()!=1578 or c.by_id.size()!=1578 or c.eras.size()!=17 or c.volumes.size()!=3:failures.append("catalog count")
	for part:int in [1,2,3]:
		for n:int in range(1,771 if part==3 else 405):
			if not c.by_id.has("P%d-%d"%[part,n]):failures.append("missing source id")
	if c.matching("",-1,"all",state).size()!=1578:failures.append("all filter")
	if c.matching("",-1,"owned",state).size()!=0:failures.append("invented stock")
	state.add("sulfur",3)
	if c.owned(c.by_id["P1-18"],state)!=3:failures.append("real inventory link")
	if c.matching("P1-18",-1,"owned",state).is_empty():failures.append("owned filter")
	if c.matching("",-1,"all",state,3).size()!=770:failures.append("volume three filter")
	if c.matching("P3-7",-1,"all",state).size()!=1:failures.append("exact id filter")
	if c.owned(c.by_id["P3-659"],state)!=3:failures.append("shared stock link")
	for item:Dictionary in c.entries:
		if not item.has("guide") or not ResourceLoader.exists(str(item.guide.image),"Texture2D"):failures.append("missing guide artwork "+str(item.id))
		if item.status=="reference_only" and str(item.guide.mode)!="pending":failures.append("fake route "+str(item.id))
	var sites:Array=[[3,7,"berries",4]]
	var nearest:=Guide.nearest_starter(state,sites,Vector3.ZERO,"berries")
	if nearest.is_empty() or nearest.at!=Vector2(3,7):failures.append("starter site")
	state.world().removed["starter-0"]=state.tick+100
	if not Guide.nearest_starter(state,sites,Vector3.ZERO,"berries").is_empty():failures.append("depleted site advertised")
	state.world().removed.erase("starter-0")
	if Guide.visual_label(c.by_id["P3-186"])!="Original stylized specimen portrait":failures.append("crop image")
	if Guide.PORTRAITS.size()!=27:failures.append("specimen portrait coverage")
	for id:String in Guide.PORTRAITS:
		var art:Texture2D=Guide.PORTRAITS[id]
		if art==null or art.get_width()!=320 or art.get_height()!=240:failures.append("portrait dimensions "+id)
	if Guide.texture(c.by_id["P3-421"])!=Guide.PORTRAITS["copper_ore"]:failures.append("copper portrait binding")
	state.spend({"sulfur":3})
	if not c.acquired(c.by_id["P1-18"],state) or c.owned(c.by_id["P1-18"],state)!=0:failures.append("persistent acquisition")
	var restored:=State.new()
	if not restored.restore(JSON.parse_string(JSON.stringify(state.snapshot()))) or not restored.has_acquired("sulfur"):failures.append("acquisition save roundtrip")
	var malformed:=state.snapshot()
	malformed.worlds.overworld.discovery_acquired["fake_item"]=true
	if restored.restore(malformed):failures.append("invalid acquisition id accepted")
	var before:=state.snapshot()
	var ui:=UI.new()
	root.add_child(ui)
	ui.setup(state)
	if ui.visible_rows.size()!=20:failures.append("bounded rows")
	if ui.category_rail.get_parent()!=ui.browse_split or ui.results.get_parent().get_parent()!=ui.browse_split:failures.append("reference browsing columns")
	var selected_before:String=str(ui.selected.id)
	ui.gallery_button.button_pressed=true
	if not ui.gallery_mode or ui.results.icon_mode!=ItemList.ICON_MODE_TOP or ui.results.max_columns!=2:failures.append("gallery mode")
	if ui.visible_rows.size()!=20 or str(ui.selected.id)!=selected_before:failures.append("gallery selection preserved")
	ui.gallery_button.button_pressed=false
	if ui.gallery_mode or ui.results.icon_mode!=ItemList.ICON_MODE_LEFT or ui.results.max_columns!=1:failures.append("list mode restored")
	ui.choose_group("minerals")
	if ui.found.is_empty():failures.append("minerals category")
	ui.choose_group("all")
	ui.query.text="P3-421"
	ui.refresh(true)
	if ui.selected.is_empty() or not ui.scan_button.visible:failures.append("copper locator")
	if ui.target!=null:failures.append("invented copper waypoint")
	if ui.map_preview.terrain==null:failures.append("local survey texture")
	if not ui.model.visible or ui.model.current_id!="copper_ore":failures.append("copper specimen")
	if ui.model.specimen.mesh==null:failures.append("specimen mesh")
	if ui.entry_code.text!="P3-421":failures.append("specimen source identity")
	if not ui.model.field_diorama.visible or ui.model.field_diorama.get_child_count()<20:failures.append("field stage")
	if StudioMaterials.MINERALS.size()!=10 or StudioMaterials.BOTANICAL.size()!=17:failures.append("studio material coverage")
	if StudioMaterials.GRAIN.width!=2048 or StudioMaterials.GRAIN.height!=2048 or StudioMaterials.STRUCTURE.width!=2048 or StudioMaterials.STRUCTURE.height!=2048:failures.append("studio 2k dimensions")
	var copper_material:ShaderMaterial=ui.model.specimen.material_override
	if not copper_material.get_shader_parameter("has_painted"):failures.append("copper painted texture binding")
	var copper_paint:Texture2D=copper_material.get_shader_parameter("paint_color")
	if copper_paint==null or copper_paint.get_width()!=4096 or copper_paint.get_height()!=4096:failures.append("copper 4k dimensions")
	for id:String in StudioMaterials.MINERALS.keys()+StudioMaterials.BOTANICAL.keys():
		for path:String in StudioMaterials.paint_paths(id):
			if not ResourceLoader.exists(path,"Texture2D"):failures.append("missing painted map "+path)
	if copper_material.get_shader_parameter("grain_map")!=StudioMaterials.GRAIN:failures.append("mineral texture binding")
	if not is_equal_approx(float(copper_material.get_shader_parameter("mineral_metal")),.35):failures.append("copper material profile")
	var rotation:Vector3=ui.model.pivot.rotation
	ui.model.rotate_by(25.0)
	if ui.model.pivot.rotation.is_equal_approx(rotation):failures.append("specimen rotation")
	var original_size:float=ui.model.camera.size
	ui.specimen_action(3)
	if ui.model.camera.size>=original_size:failures.append("specimen zoom")
	for i:int in range(30):ui.model.zoom_by(1.2)
	if not is_equal_approx(ui.model.zoom_factor,2.4):failures.append("zoom upper bound")
	ui.model.tilt_by(100.0)
	if not is_equal_approx(ui.model.orbit_pitch,68.0):failures.append("orbit pitch bound")
	ui.specimen_action(4)
	if not is_equal_approx(ui.model.camera.size,original_size) or not is_equal_approx(ui.model.zoom_factor,1.0):failures.append("specimen reset")
	ui.model.show_item("quartz")
	if ui.model.accents.get_child_count()!=5:failures.append("quartz crystal silhouette")
	if ui.model.fit_radius<1.65 or not is_equal_approx(ui.model.zoom_factor,1.0):failures.append("quartz fit/reset")
	ui.model.show_item("coal")
	if ui.model.accents.get_child_count()!=0:failures.append("specimen accents leaked")
	if ui.model.specimen.mesh==null or ui.model.specimen.mesh.get_surface_count()!=1:failures.append("coal mesh")
	ui.query.text="P3-186"
	ui.refresh(true)
	if not ui.model.visible or ui.model.current_id!="barley_produce":failures.append("botanical barley viewer")
	if not ui.model.botanical.visible or ui.model.specimen.visible:failures.append("botanical isolation")
	if ui.model.field_diorama.visible:failures.append("rock stage leaked into plant")
	if ui.model.botanical.geometry.get_child_count()==0:failures.append("botanical geometry")
	else:
		var plant_model:MeshInstance3D=ui.model.botanical.geometry.get_child(0)
		for surf:int in range(plant_model.mesh.get_surface_count()):
			var override_material:Material=plant_model.get_surface_override_material(surf)
			if not override_material is ShaderMaterial or override_material.shader!=StudioMaterials.Plant:failures.append("botanical studio material")
			if plant_model.mesh.surface_get_material(surf)==override_material:failures.append("shared botanical mesh mutated")
			if override_material is ShaderMaterial and not override_material.get_shader_parameter("has_painted"):failures.append("barley painted material")
	ui.query.text="P3-421"
	ui.refresh(true)
	if ui.model.botanical.visible or not ui.model.specimen.visible:failures.append("mineral switch restores stage")
	ui.query.text="P2-404"
	ui.refresh(true)
	if ui.visible_rows.size()!=1 or ui.visible_rows[0].id!="P2-404":failures.append("last reference reachable")
	ui.query.text="P3-770"
	ui.refresh(true)
	if ui.visible_rows.size()!=1 or ui.visible_rows[0].id!="P3-770":failures.append("part three end reachable")
	if state.snapshot()!=before:failures.append("catalog mutated game state")
	ui.queue_free()
	print("DISCOVERY_CATALOG failures=",failures)
	quit(0 if failures.is_empty() else 1)
