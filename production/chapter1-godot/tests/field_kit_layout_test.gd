extends SceneTree

var g:Node3D
var ok:=0
var bad:=0
var render:=false

func _initialize() -> void:
	call_deferred("run")

func check(p:bool,msg:String) -> void:
	ok+=1
	if not p:
		bad+=1
		printerr("FAIL: "+msg)

func wait_frames(n:int) -> void:
	for i in n:
		await process_frame

func photo(label:String) -> void:
	if not render: return
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	frame.resize(1080,608,Image.INTERPOLATE_LANCZOS)
	check(frame.save_jpg("res://build/"+label+".jpg",.85)==OK,"saved "+label)

func layout(label:String) -> void:
	var menu:Control=g.shell
	var view:Rect2=menu.scroller.get_global_rect()
	var feedback:Rect2=menu.badge.get_global_rect()
	var nav:Rect2=menu.hint.get_global_rect()
	check(view.size.y>120. and not view.intersects(feedback) and not nav.intersects(feedback) and not view.intersects(nav),label+" footer does not overlap")
	check(nav.end.y<=root.get_visible_rect().end.y,label+" navigator remains on screen")

func run() -> void:
	if "--qa-fresh" not in OS.get_cmdline_user_args() or "--qa-campaign" not in OS.get_cmdline_user_args():
		quit(2)
		return
	render=DisplayServer.get_name()!="headless"
	if render: DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720)
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	await wait_frames(4)
	check(g.shell.title_art.visible and g.shell.title_art.texture!=null,"title has native original coastal art")
	check(g.shell.brand_crest.texture!=null and g.shell.actions["new"].icon!=null and g.shell.actions["settings"].icon!=null,"title uses source artwork and functional icon-led actions")
	await wait_frames(10)
	await photo("title-art")
	check(g.shell.title_detail_status.text.contains("expedition") or g.shell.title_detail_status.text.contains("Expedition"),"title status describes actual save availability")
	g.shell.actions["new"].pressed.emit()
	check(g.screen_story.playing and g.screen_story.progress.value==0.,"cinematic progress starts from actual elapsed time")
	g.screen_story.advance(2.0)
	check(g.screen_story.current_shot==0 and g.screen_story.progress.value>=2.,"cinematic title and progress follow the real shot")
	await wait_frames(3)
	await photo("opening-art")
	g.screen_story.finish()
	await wait_frames(15)
	g.state.add("wood",8)
	g.state.add("stone",4)
	g.show_shell("pause")
	check(not g.shell.title_art.visible and g.shell.pause_status.text.contains("HP") and g.shell.pause_status.text.contains("Blueprints"),"pause uses live expedition summary instead of title art")
	await wait_frames(12)
	await photo("pause-art")
	g.resume_game()
	await wait_frames(5)
	await photo("survival-hud")
	g.show_shell("pause")
	var old_settings: Dictionary = g.prefs.values.duplicate(true)
	var old_state: Dictionary = g.state.snapshot()
	g.route_menu("settings")
	await wait_frames(12)
	check(g.shell.settings_controls.size()==8,"every existing preference has an accessible visible control")
	check(root.gui_get_focus_owner()==g.shell.settings_controls["field_of_view"],"settings opens with first slider focused")
	var volume: HSlider = g.shell.settings_controls["volume"]
	volume.value=.35
	check(is_equal_approx(g.prefs.values.volume,.35),"slider applies the real preference")
	check(g.shell.page_illustration.texture!=null,"settings owns a distinct illustration")
	await photo("settings-art")
	g.route_menu("reset-settings")
	check(g.prefs.values==g.prefs.OPTIONS and g.state.snapshot()==old_state,"reset restores only settings, not expedition state")
	for setting: String in old_settings:
		g.update_preference(setting,old_settings[setting])
	g.back_or_pause()
	check(g.shell.current=="pause","settings returns to originating pause")
	g.resume_game()
	g.handle_key(KEY_I)
	await wait_frames(8)
	check(is_instance_valid(g.shell.kit_layout) and g.shell.kit_layout.get_child_count()==3,"one dashboard contains pack, craft and survivor columns")
	check(g.shell.survivor_meters.size()==4,"all four live vitals are present")
	for meter: ProgressBar in g.shell.survivor_meters.values():
		check(meter.is_visible_in_tree() and not g.shell.kit_scrolls["survivor"].is_ancestor_of(meter),"vitals remain visible outside the portrait scroll")
		check(g.shell.kit_frames["survivor"].get_global_rect().encloses(meter.get_global_rect()),"vital fits the survivor station at 720p")
	check(g.shell.stock_grid.get_child_count()==g.state.ITEMS.size(),"every real material has exactly one tile")
	var studio_before: Dictionary=g.state.snapshot()
	g.shell.select_stock("quartz")
	g.shell.toggle_studio(false)
	var studio=g.shell.stock_studio
	check(studio.selected=="quartz" and studio.view.own_world_3d and studio.model.get_child_count()==6,"quartz inspection builds isolated 3D geometry")
	var old_angle: float=studio.angle
	studio.rotate_item(.48)
	check(not is_equal_approx(old_angle,studio.angle) and g.state.snapshot()==studio_before,"3D inspection rotates without world mutation")
	g.shell.toggle_studio(false)
	check(not studio.visible,"inspection closes without leaving inventory")
	check(g.shell.theme.default_font!=null and g.shell.headline.get_theme_font("font")!=g.shell.theme.default_font,"display and reading typography are distinct")
	for id: String in g.state.ITEMS:
		check(g.shell.kit_items[id].icon.get_size()==Vector2(256,256),"material illustration imports at authored resolution: "+id)
	for id: String in g.state.RECIPES:
		var asset: Texture2D=load("res://presentation/icons/%s.svg"%id)
		check(asset!=null and asset.get_size()==Vector2(256,256),"recipe illustration imports at authored resolution: "+id)
	var search_state: Dictionary=g.state.snapshot()
	g.shell.stock_search.text="quartz"
	g.shell.stock_search.text_changed.emit("quartz")
	check(g.shell.kit_items["quartz"].visible and not g.shell.kit_items["wood"].visible,"stock search filters actual material IDs")
	g.shell.stock_search.text="invalid"
	g.shell.stock_search.text_changed.emit("invalid")
	check(g.shell.stock_empty.visible and not g.shell.kit_detail_card.visible,"empty search shows no stale detail")
	g.shell.stock_search.text=""
	g.shell.stock_search.text_changed.emit("")
	g.shell.stock_sort.item_selected.emit(1)
	check(g.shell.stock_grid.get_child(0)==g.shell.kit_items["wood"],"quantity sort shows highest existing stock first")
	g.shell.stock_sort.item_selected.emit(0)
	g.shell.recipe_search.text="hammer"
	g.shell.recipe_search.text_changed.emit("hammer")
	check(g.shell.recipe_cards["hammer"].visible and not g.shell.recipe_cards["camp"].visible,"blueprint search filters existing recipes")
	g.shell.recipe_search.text=""
	g.shell.recipe_search.text_changed.emit("")
	check(g.state.snapshot()==search_state,"search and sort do not change expedition state")
	var old_bag: Dictionary = g.state.bag.duplicate(true)
	var wood_tile: Button = g.shell.actions["stock-wood"]
	wood_tile.pressed.emit()
	check(g.shell.kit_selected=="wood" and g.shell.kit_detail_title.text.contains("×8") and g.shell.kit_detail_icon.texture!=null,"select wood displays its live count and illustration")
	g.shell.actions["stock-stone"].grab_focus()
	await wait_frames(3)
	check(g.shell.kit_selected=="stone" and g.shell.kit_detail_title.text.contains("×4") and g.state.bag==old_bag,"focus changes details without spending stock")
	g.shell.apply_stock_filter("supplies")
	check(g.shell.actions["stock-berries"].visible and g.shell.actions["stock-water"].visible and not g.shell.actions["stock-wood"].visible,"supply filter exposes only real consumables")
	check(g.shell.kit_selected in ["berries","water"] and g.shell.kit_use.disabled,"empty supplies cannot be consumed")
	g.shell.apply_stock_filter("materials")
	check(g.shell.actions["stock-wood"].visible and not g.shell.actions["stock-water"].visible and g.state.bag==old_bag,"filter is presentation only")
	g.shell.apply_stock_filter("all")
	g.shell.select_stock("stone")
	check(g.shell.kit_detail_title.text.contains("×4") and not g.shell.kit_use.visible,"material has no fictitious use command")
	check(g.shell.kit_scrolls.size()==3 and g.shell.kit_scrolls["pack"]!=g.shell.kit_scrolls["craft"],"each native station has independent scrolling")
	check(g.shell.kit_link_buttons.has("bench"),"selected stone links to an actual matching blueprint")
	g.shell.kit_link_buttons["bench"].pressed.emit()
	await wait_frames(4)
	check(g.shell.kit_recipe_selected=="bench" and g.state.bag==old_bag,"material-to-blueprint link inspects without crafting")
	g.shell.select_stock("stone")
	var portrait = g.shell.kit_portrait
	check(is_instance_valid(portrait) and portrait.viewport.own_world_3d and portrait.model.preview_only,"portrait uses isolated standard Anfa without private review assets")
	check(portrait.viewport.size==Vector2i(480,360) and g.shell.kit_nav_buttons["pack"].icon!=null,"higher-resolution preview and native section icons")
	await photo("kit-art")
	var angle: float = portrait.angle
	var saved_state: Dictionary = g.state.snapshot()
	portrait.rotate_portrait(.45)
	check(not is_equal_approx(portrait.angle,angle) and g.state.snapshot()==saved_state,"portrait rotation changes only presentation")
	g.shell.focus_kit_section("craft")
	await wait_frames(3)
	check(g.shell.kit_columns["craft"].is_ancestor_of(root.gui_get_focus_owner()),"craft navigation focuses a real recipe")
	var hammer:Button=g.shell.actions["craft-hammer"]
	g.shell.apply_recipe_filter("ready")
	check(not g.shell.recipe_cards["hammer"].visible and g.shell.recipe_cards["bench"].visible,"ready filter uses actual recipe gates")
	g.shell.apply_recipe_filter("locked")
	check(g.shell.recipe_cards["hammer"].visible and not g.shell.recipe_cards["bench"].visible,"needs-work filter uses actual recipe gates")
	g.shell.apply_recipe_filter("all")
	check(g.shell.recipe_progress.value==0 and g.state.bag==old_bag,"blueprint browsing never spends materials")
	check(hammer.text.contains("First complete: workbench."),"craft dependency visible in the recipe before click")
	hammer.grab_focus()
	await wait_frames(8)
	await photo("kit-locked")
	hammer.pressed.emit()
	await wait_frames(5)
	check(g.shell.badge.text=="First complete: workbench." and g.state.count("wood")==8 and not g.state.world().buildings.has("hammer"),"failed recipe stays explainable and does not spend materials")
	check(g.shell.feedback_kind=="blocked" and g.shell.feedback_icon.visible,"blocked craft has its own illustrated feedback")
	layout("720p")
	var kiln:Button=g.shell.actions["craft-kiln"]
	kiln.grab_focus()
	await wait_frames(8)
	check(g.shell.kit_scrolls["craft"].get_global_rect().encloses(kiln.get_global_rect()),"keyboard/controller focus makes the last recipe visible in its own lane")
	var back:Button=g.shell.actions["resume"]
	back.grab_focus()
	await wait_frames(8)
	check(g.shell.kit_scrolls["survivor"].get_global_rect().encloses(back.get_global_rect()),"focus reaches Back in its own lane")
	await photo("kit-scrolled")
	g.shell.actions["craft-bench"].pressed.emit()
	await wait_frames(10)
	check(g.shell.actions["craft-hammer"].text.contains("Ready to craft"),"bench unlocks the hammer cue without reopening the kit")
	check(g.state.count("wood")==4 and g.state.count("stone")==2,"bench spends only the original costs")
	check(g.shell.recipe_progress.value==1 and g.shell.recipe_ready["hammer"],"progress and readiness reflect real crafting")
	check(g.shell.feedback_kind=="success" and g.shell.feedback_icon.visible,"committed craft shows illustrated success feedback")
	g.shell.actions["craft-hammer"].grab_focus()
	await wait_frames(8)
	await photo("kit-ready")
	var ready_hammer: Button=g.shell.actions["craft-hammer"]
	var click_at: Vector2=ready_hammer.get_global_rect().get_center()
	var motion:=InputEventMouseMotion.new()
	motion.position=click_at
	root.push_input(motion,true)
	await wait_frames(4)
	check(ready_hammer.get_global_rect().has_point(click_at),"hover does not move the craft button out from under the pointer")
	for down: bool in [true,false]:
		var click:=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT
		click.position=click_at
		click.pressed=down
		root.push_input(click,true)
		await wait_frames(2)
	await wait_frames(8)
	check(g.state.world().buildings.has("hammer") and g.state.count("wood")==2 and g.state.count("stone")==0,"real hammer craft still works and spends once")
	layout("720p after craft")
	check(g.shell.kit_selected=="stone" and g.shell.kit_detail_title.text.contains("×0"),"selected stone count refreshes after successful crafting")
	check(g.shell.kit_active_section=="craft","craft transaction keeps the craft station active")
	check(g.shell.completed_strip.get_child_count()==2,"completed blueprints remain inspectable")
	var tech_state: Dictionary=g.state.snapshot()
	g.route_menu("technology")
	await wait_frames(8)
	check(g.shell.current=="technology" and g.shell.tech_atlas.cards.size()==9,"technology atlas shows every real dependency node")
	check(g.shell.fixed_atlas_back.is_visible_in_tree() and not g.shell.scroller.is_ancestor_of(g.shell.fixed_atlas_back),"atlas back stays outside scrolling catalog")
	check(g.shell.fixed_atlas_back.get_global_rect().end.y<=root.get_visible_rect().end.y,"atlas back is on screen")
	check(g.shell.page_heading.is_ancestor_of(g.shell.fixed_atlas_back),"atlas return shares title row")
	var atlas_view: Rect2=g.shell.scroller.get_global_rect()
	for card: Button in g.shell.tech_atlas.cards.values():
		check(atlas_view.grow(1.).encloses(card.get_global_rect()),"all atlas cards fully visible at initial 720p: "+card.text)
	check(g.shell.tech_atlas.status_by_id["bench"]=="COMPLETE" and g.shell.tech_atlas.status_by_id["hammer"]=="COMPLETE","atlas reflects committed progression")
	check(g.shell.tech_atlas.status_by_id["beacon"]=="LOCKED","beacon remains gated by optics")
	g.shell.tech_atlas.select("lens")
	check(g.shell.tech_atlas.selected=="lens" and g.state.snapshot()==tech_state,"technology inspection never changes state")
	check(g.shell.atlas_surface.visible and g.shell.tech_atlas.cards["lens"].get_theme_stylebox("normal") is StyleBoxTexture,"technology uses shared artistic surface")
	check(g.shell.page_illustration.texture!=null and g.shell.page_illustration.visible,"technology has its own wide-screen visual heading")
	await photo("technology-art")
	g.shell.tech_atlas.action.pressed.emit()
	await wait_frames(5)
	check(g.shell.current=="kit" and g.shell.kit_recipe_selected=="lens" and g.state.snapshot()==tech_state,"technology atlas navigates to the existing recipe without crafting")
	var equipped_before: Dictionary=g.state.snapshot()
	var actual_tool: String=g.avatar.carried_tool
	g.shell.preview_equipment("hammer")
	check(g.shell.kit_portrait.tool=="hammer" and g.avatar.carried_tool==actual_tool and g.state.snapshot()==equipped_before,"equipment inspection changes isolated portrait only")
	g.shell.actions["opening-routes"].pressed.emit()
	g.back_or_pause()
	await wait_frames(4)
	check(g.shell.current=="kit","Back returns from optional routes to Field Kit")
	g.shell.actions["kit-asag"].pressed.emit()
	await wait_frames(3)
	check(g.asag.visible and not g.shell.visible,"kit opens actual science atlas")
	await photo("asag-art")
	g.back_or_pause()
	await wait_frames(3)
	check(g.shell.visible and g.shell.current=="kit" and not g.asag.visible,"atlas returns to originating kit rather than live gameplay")
	root.size=Vector2i(1920,1080)
	await wait_frames(6)
	layout("1080p")
	g.state.food=60
	g.state.add("berries",2)
	g.show_shell("kit")
	g.shell.apply_stock_filter("supplies")
	g.shell.select_stock("berries")
	check(g.shell.kit_use.visible and not g.shell.kit_use.disabled,"selected food offers a real direct use action")
	g.shell.kit_use.pressed.emit()
	await wait_frames(5)
	check(g.state.food==80 and g.state.count("berries")==1,"selected item use consumes one berry through existing transaction")
	g.state.food=93
	g.show_shell("kit")
	g.shell.apply_stock_filter("supplies")
	g.shell.select_stock("berries")
	check(g.shell.kit_use.text.contains("+7 food"),"consumption preview uses capped recovery")
	g.shell.kit_use.pressed.emit()
	check(g.state.food==100 and g.state.count("berries")==0,"capped gain preserves existing single-unit transaction")
	check(g.hud.pickup_label.text=="+7 food  |  0 left","receipt agrees with committed recovery and remaining stock")
	g.shell.apply_stock_filter("all")
	root.size=Vector2i(1600,900)
	await wait_frames(6)
	layout("900p")
	root.size=Vector2i(900,600)
	await wait_frames(8)
	# Force the layout's own logical size as project stretch can retain a larger canvas.
	g.shell.size=Vector2(900,600)
	g.shell.reflow()
	g.shell.focus_kit_section("craft")
	await wait_frames(4)
	check(g.shell.kit_compact and g.shell.kit_frames["craft"].visible and not g.shell.kit_frames["pack"].visible,"compact navigation presents a single real section")
	check(not g.shell.scroller.is_ancestor_of(g.shell.kit_nav),"navigation stays outside the scrolling content")
	g.shell.focus_kit_section("pack")
	check(g.shell.kit_frames["pack"].visible and not g.shell.kit_frames["craft"].visible,"pack tab restores the same inventory controls")
	check(not g.shell.page_illustration.visible,"compact layout suppresses optional art to preserve interaction space")
	layout("compact")
	print("FIELD KIT: ",ok," checks, ",bad," failures")
	quit(1 if bad else 0)

