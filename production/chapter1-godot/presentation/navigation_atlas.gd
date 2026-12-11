extends Control
const Vertical=preload("res://physics/vertical_terrain.gd")
const Geology=preload("res://geology/strata.gd")
## Seed-derived topographic navigation. No second 3D camera, no fake roads.
const SEA_LEVEL=preload("res://physics/ocean_motion.gd").SURFACE
const SIDE:=129
const IMAGE_SIDE:=257
const IMAGE_STEP:=1.0
const TileWorker=preload("res://presentation/atlas_tile_worker.gd")
const Overview=preload("res://presentation/atlas_overview_worker.gd")
var overview_thread:=Thread.new()
var overview_ticket:=0
var overview_tex:ImageTexture
var overview_center:=Vector2.ZERO
var overview_step:=0
var overview_requested:Dictionary={}
var overview_dirty:=true
var tile_thread:=Thread.new()
var worker_ticket:=0
var queued_bake:Dictionary={}
var worker_install:Dictionary={}
var install_cursor:=0
var worker_mode:=false
var manual_allowed:=true
var label_boxes:Array[Rect2]=[]
var label_queue:Array[Dictionary]=[]
var mask_material:ShaderMaterial
const STEP:=2.0
const HALF:=128.0
const MINT:=Color("#a0e5d1")
const GOLD:=Color("#f4c47e")
const INK:=Color("#10232b")
var game:Node3D
var full:=false
var center:=Vector2.ZERO
var tile_center:=Vector2(INF,INF)
var map_img:Image
var map_tex:ImageTexture
# Coarse visual-only preview. Never used for GPS, edit validation or saved state.
const PREVIEW_SIDE:=33
const PREVIEW_STEP:=8.0
const OPEN_BUDGET_US:=4500
var preview_img:Image
var preview_tex:ImageTexture
var preview_center:=Vector2(INF,INF)
var preview_cursor:=0
var preview_started_us:=0
var preview_last_us:=0
var preview_building:=false
# Canvas commands may still reference a texture after the script swaps its field.
# Keep a bounded set of old RIDs alive through queued redraws.
var retired_textures:Array[ImageTexture]=[]
var fallback_tex:ImageTexture
var fallback_center:=Vector2(INF,INF)
var trace_atlas:=false

func retire_texture(tex:ImageTexture)->void:
	if tex==null:return
	retired_textures.append(tex)
	while retired_textures.size()>6:
		retired_textures.pop_front()

func trace_stage(stage:String,started:int)->void:
	if trace_atlas:
		print("WH_ATLAS_STAGE ",JSON.stringify({"stage":stage,"us":Time.get_ticks_usec()-started,"frame":Engine.get_process_frames(),"center":str(pending_center),"full":full}))

func set_guidance(pin:Dictionary,allow_manual:bool=true)->void:
	if objective==pin and manual_allowed==allow_manual:return
	objective=pin.duplicate()
	manual_allowed=allow_manual
	route.clear()
	route_start=Vector2(INF,INF)
	queue_redraw()

func manual_visible()->bool:
	return has_waypoint and manual_allowed

func display_distance(p:Vector2)->String:
	var d:=here().distance_to(p)
	return "NEARBY" if d<2. else "%d m"%ceili(d)

func cancel_worker()->void:
	worker_ticket+=1
	queued_bake.clear()
	worker_install.clear()
	worker_mode=false

func schedule_worker()->void:
	worker_ticket+=1
	worker_install.clear()
	install_cursor=0
	worker_mode=true
	queued_bake={"ticket":worker_ticket,"origin":Vector2i(pending_center-Vector2.ONE*HALF),"seed":game.state.seed_value,"world":pending_world,"terrain":game.state.world().get("terrain",{}).duplicate(true),"columns":edited_columns.duplicate(true)}
	# A single worker, latest request wins; never wait for an active worker on a gameplay frame.

func _exit_tree()->void:
	if tile_thread.is_started():tile_thread.wait_to_finish()
	if overview_thread.is_started():overview_thread.wait_to_finish()

func poll_worker(started:int,budget:int)->void:
	if tile_thread.is_started() and not tile_thread.is_alive():
		var result:Variant=tile_thread.wait_to_finish()
		if result is Dictionary and int(result.get("ticket",-1))==worker_ticket and worker_mode:
			worker_install=result
			install_cursor=0
			if trace_atlas:print("WH_ATLAS_WORKER ",JSON.stringify({"us":result.us,"ticket":worker_ticket,"frame":Engine.get_process_frames()}))
		elif worker_mode and queued_bake.is_empty():
			worker_mode=false # failed worker: exact serial fallback
	if not tile_thread.is_started() and not queued_bake.is_empty():
		var job:=queued_bake
		queued_bake={}
		if tile_thread.start(TileWorker.bake.bind(job))!=OK:
			worker_mode=false # exact serial fallback, not a fake ready flag
		return
	if worker_install.is_empty():return
	var mask:PackedByteArray=worker_install.walkable
	while install_cursor<SIDE*SIDE and Time.get_ticks_usec()-started<budget:
		var gx:int=install_cursor%SIDE
		var gz:int=int(install_cursor/SIDE)
		grid.set_point_solid(Vector2i(gx,gz),mask[install_cursor]==0)
		install_cursor+=1
	if install_cursor<SIDE*SIDE:return
	heights=worker_install.heights
	walkable=mask
	map_img=Image.create_from_data(IMAGE_SIDE,IMAGE_SIDE,false,Image.FORMAT_RGB8,worker_install.rgb)
	worker_install.clear()
	worker_mode=false
	publish_tile()
var next_row:=IMAGE_SIDE
var pending_center:=Vector2.ZERO
var pending_world:=""
var zoom:=1.0
var show_resources:=false
var show_landmarks:=true
var waypoint:=Vector2.ZERO
var has_waypoint:=false
var seen:Dictionary={}
var last_session:=""
var dragged:=false
var drag_distance:=0.0
var drag_start:=Vector2.ZERO
var last_mouse:=Vector2.ZERO
var timer:=0.0
var mini_rect:=Rect2()
var map_rect:=Rect2()
var objective:Dictionary={}
var grid:=AStarGrid2D.new()
var walkable:=PackedByteArray()
var route:PackedVector2Array=PackedVector2Array()
var route_start:=Vector2(INF,INF)
var route_goal:=Vector2(INF,INF)
var route_ready:=false
var prior_mouse:=0
var cursor_held:=false
const WORK_BUDGET_US:=1500
const STRIDE:=IMAGE_SIDE+2
var heights:=PackedFloat32Array()
var edited_columns:Dictionary={}
var phase:=0 # 0 height, 1 paint/grid, 2 idle
var cursor:=0
var pending_rect:=Rect2i()
var pending_dirty:=Rect2i()
var max_slice_us:=0
var total_slices:=0
var last_layout:=Rect2()

func setup(owner:Node3D)->void:
	game=owner
	trace_atlas="--qa-profile-atlas" in OS.get_cmdline_user_args()
	name="NavigationAtlas"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	focus_mode=Control.FOCUS_ALL
	set_process(true)
	mask_material=ShaderMaterial.new()
	mask_material.shader=preload("res://presentation/atlas_circle.gdshader")
	material=mask_material

func here()->Vector2:
	return Vector2(game.player.global_position.x,game.player.global_position.z)

func active()->bool:
	return is_instance_valid(game.player) and game.expedition_started and not game.inside_shelter and not game.story_playing()

func open_map()->void:
	if full or not active() or game.shell.visible or game.asag.visible or game.lock_input or (is_instance_valid(game.builder) and game.builder.active):return
	full=true
	center=here()
	zoom=1.0
	game.show_shell("pause")
	mouse_filter=Control.MOUSE_FILTER_STOP
	grab_focus()
	queue_redraw()

func close_map()->void:
	if not full:return
	full=false
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	release_focus()
	game.resume_game()
	queue_redraw()

func toggle()->void:
	if full:close_map()
	else:open_map()

func focus_cursor(held:bool)->void:
	if full or not active() or game.shell.visible or game.asag.visible:return
	if held and not cursor_held:
		prior_mouse=Input.mouse_mode
		cursor_held=true
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	elif not held and cursor_held:
		cursor_held=false
		Input.mouse_mode=prior_mouse

# Highest positive-to-negative density crossing along each integer column.
# Marching tetrahedra interpolate the same vertical lattice edge. A roof remains
# a roof on a top-down map; this does not pretend to show underground tunnels.
func rebuild_column_index()->void:
	edited_columns.clear()
	var edits:Dictionary=game.state.world().get("volume",{})
	for key:String in edits:
		var parts:PackedStringArray=key.split(":")
		if parts.size()!=3:continue
		var at:=Vector2i(int(parts[0]),int(parts[2]))
		var column:Dictionary=edited_columns.get(at,{})
		column[int(parts[1])]=float(edits[key])
		edited_columns[at]=column

func surface_height(x:int,z:int)->float:
	var base:float=game.state.height(x,z,pending_world)
	var at:=Vector2i(x,z)
	var caves:Array[Dictionary]=game.state.caves() if pending_world==game.state.occupied else Geology.cave_layout(game.state.seed_value,pending_world)
	return Geology.column_surface(at,base,edited_columns.get(at,{}),caves)

func request_tile(at:Vector2)->void:
	var request_started:=Time.get_ticks_usec()
	pending_center=Vector2(roundf(at.x/64.)*64.,roundf(at.y/64.)*64.)
	pending_world=game.state.occupied
	rebuild_column_index()
	preview_img=Image.create(PREVIEW_SIDE,PREVIEW_SIDE,false,Image.FORMAT_RGB8)
	retire_texture(preview_tex)
	retire_texture(fallback_tex)
	fallback_tex=null
	preview_tex=null
	preview_center=pending_center
	preview_cursor=0
	preview_started_us=Time.get_ticks_usec()
	preview_building=true
	map_img=Image.create(IMAGE_SIDE,IMAGE_SIDE,false,Image.FORMAT_RGB8)
	heights.resize(STRIDE*STRIDE)
	next_row=0
	phase=0
	cursor=0
	pending_dirty=Rect2i()
	pending_rect=Rect2i(0,0,STRIDE,STRIDE)
	walkable.resize(SIDE*SIDE)
	grid.region=Rect2i(0,0,SIDE,SIDE)
	grid.cell_size=Vector2.ONE
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	var grid_started:=Time.get_ticks_usec()
	grid.update()
	trace_stage("grid_update",grid_started)
	route_ready=false
	route.clear()
	if "--qa-atlas-serial" in OS.get_cmdline_user_args():cancel_worker()
	else:schedule_worker()
	trace_stage("request_tile",request_started)
	queue_redraw()

func invalidate_surface(at:Vector3i)->void:
	overview_ticket+=1
	overview_dirty=true
	# Called only after the canonical terrain transaction commits successfully.
	if pending_world!=game.state.occupied or map_img==null:return
	var xy:=Vector2i(Vector2(at.x,at.z)-pending_center+Vector2.ONE*HALF)
	var changed:=Rect2i(xy-Vector2i(4,4),Vector2i(9,9)).intersection(Rect2i(0,0,STRIDE,STRIDE))
	if not changed.has_area():return
	retire_texture(preview_tex)
	retire_texture(fallback_tex)
	fallback_tex=null
	preview_tex=null
	preview_building=false
	rebuild_column_index()
	queue_redraw()
	if worker_mode:
		# Restart against the committed snapshot. Never publish a superseded result.
		schedule_worker()
		return
	if next_row<IMAGE_SIDE:
		# Let current work finish; resample changed cells before publication.
		pending_dirty=changed if not pending_dirty.has_area() else pending_dirty.merge(changed)
		return
	begin_local(changed)

func begin_local(changed:Rect2i)->void:
	pending_rect=changed
	cursor=0
	phase=0
	next_row=0
	route_ready=false
	route.clear()

func height_at(x:int,z:int)->float:
	return heights[z*STRIDE+x]

func paint_cell(x:int,z:int)->void:
	var h:=height_at(x,z)
	var hx:=height_at(x+1,z)
	var hz:=height_at(x,z+1)
	var grade:=clampf((h-hx+h-hz)*.17,-.22,.22)
	var col:=Color("#112f40").lerp(Color("#427d84"),clampf((h-SEA_LEVEL+4.)/4.,0.,1.))
	if h>=SEA_LEVEL:
		col=Color("#47705d").lerp(Color("#b4b395"),clampf((h-SEA_LEVEL)/12.,0.,1.)) if h<=13.5 else Vertical.relief_color(h)
		if h<SEA_LEVEL+.50:col=Color("#c9b28b")
		elif fposmod(h,2.0)<.18:col=col.darkened(.19)
		col=col.lightened(grade) if grade>0. else col.darkened(-grade)
	map_img.set_pixel(x,z,col)
	if x%2==0 and z%2==0:
		var gx:int=x>>1
		var gz:int=z>>1
		var rx:=height_at(x+2,z)
		var rz:=height_at(x,z+2)
		walkable[gz*SIDE+gx]=1 if minf(h,minf(rx,rz))>=SEA_LEVEL+.25 and maxf(absf(h-rx),absf(h-rz))<1.25 else 0
		grid.set_point_solid(Vector2i(gx,gz),walkable[gz*SIDE+gx]==0)

func sample_preview(started:int,budget:int)->void:
	while preview_building and Time.get_ticks_usec()-started<budget:
		var x:int=preview_cursor%PREVIEW_SIDE
		var z:int=int(preview_cursor/PREVIEW_SIDE)
		var p:=preview_center+Vector2(x,z)*PREVIEW_STEP-Vector2.ONE*HALF
		var h:=surface_height(roundi(p.x),roundi(p.y))
		var col:=Color("#112f40").lerp(Color("#427d84"),clampf((h-SEA_LEVEL+4.)/4.,0.,1.))
		if h>=SEA_LEVEL:
			col=Color("#47705d").lerp(Color("#b4b395"),clampf((h-SEA_LEVEL)/12.,0.,1.)) if h<=13.5 else Vertical.relief_color(h)
			if h<SEA_LEVEL+.5:col=Color("#c9b28b")
		preview_img.set_pixel(x,z,col)
		preview_cursor+=1
		if preview_cursor>=PREVIEW_SIDE*PREVIEW_SIDE:
			var upload_started:=Time.get_ticks_usec()
			preview_tex=ImageTexture.create_from_image(preview_img)
			trace_stage("preview_texture",upload_started)
			preview_building=false
			preview_last_us=Time.get_ticks_usec()-preview_started_us
			queue_redraw()

func publish_tile()->void:
	# One texture upload after a complete, consistent edit or tile.
	var publish_started:=Time.get_ticks_usec()
	var replacement:=ImageTexture.create_from_image(map_img)
	retire_texture(map_tex)
	# Keep the completed preview as a fallback UNDER the exact tile.
	# The old Canvas draw list also retains a live texture reference.
	if preview_tex!=null:
		retire_texture(fallback_tex)
		fallback_tex=preview_tex
		fallback_center=preview_center
		preview_tex=null
	map_tex=replacement
	preview_building=false
	tile_center=pending_center
	next_row=IMAGE_SIDE
	phase=2
	route_ready=true
	route_start=Vector2(INF,INF)
	queue_redraw()
	trace_stage("fine_publish",publish_started)

func sample_rows()->void:
	if next_row>=IMAGE_SIDE:return
	var started:=Time.get_ticks_usec()
	var count:=0
	var budget:int=OPEN_BUDGET_US if full else WORK_BUDGET_US
	if preview_building:sample_preview(started,budget)
	if worker_mode:
		poll_worker(started,budget)
		total_slices+=1
		max_slice_us=maxi(max_slice_us,Time.get_ticks_usec()-started)
		return
	while count<(2048 if full else 512) and Time.get_ticks_usec()-started<budget:
		if cursor>=pending_rect.size.x*pending_rect.size.y:
			if phase==0:
				phase=1
				cursor=0
				pending_rect=pending_rect.grow(2).intersection(Rect2i(0,0,IMAGE_SIDE,IMAGE_SIDE))
				continue
			if pending_dirty.has_area():
				var dirty:=pending_dirty
				pending_dirty=Rect2i()
				begin_local(dirty)
				continue
			publish_tile()
			break
		var x:int=pending_rect.position.x+cursor%pending_rect.size.x
		var z:int=pending_rect.position.y+int(cursor/pending_rect.size.x)
		if phase==0:
			var p:=pending_center+Vector2(x,z)-Vector2.ONE*HALF
			heights[z*STRIDE+x]=surface_height(roundi(p.x),roundi(p.y))
		else:paint_cell(x,z)
		cursor+=1
		count+=1
	total_slices+=1
	max_slice_us=maxi(max_slice_us,Time.get_ticks_usec()-started)

func _process(delta:float)->void:
	if not is_instance_valid(game) or not is_instance_valid(game.player):return
	var live:=active()
	if not live:
		mini_rect=Rect2()
		if full:
			full=false
			mouse_filter=Control.MOUSE_FILTER_IGNORE
		queue_redraw()
		return
	var session: String="%s/%s/%s"%[game.prefs.active_profile,game.state.seed_value,game.state.occupied]
	if session!=last_session:
		last_session=session
		overview_ticket+=1
		overview_dirty=true
		retire_texture(overview_tex)
		overview_tex=null
		overview_step=0
		cancel_worker()
		manual_allowed=true
		var saved:Variant=game.state.world().get("atlas_waypoint",[])
		has_waypoint=saved is Array and saved.size()==2
		if has_waypoint:waypoint=Vector2(float(saved[0]),float(saved[1]))
		seen=game.state.world().get("atlas_seen",{})
		retire_texture(map_tex)
		retire_texture(preview_tex)
		retire_texture(fallback_tex)
		fallback_tex=null
		map_tex=null
		preview_tex=null
		preview_building=false
		objective.clear()
		route.clear()
		queue_redraw()
		route_ready=false
		tile_center=Vector2(INF,INF)
		next_row=IMAGE_SIDE
	if full:
		center+=Input.get_vector("wild_left","wild_right","wild_forward","wild_back")*delta*45./zoom
		center=center.clamp(Vector2(-999800,-999800),Vector2(999800,999800))
	update_overview()
	# Keep the fine route graph around Anfa while browsing at regional scale.
	var target:=center if full and zoom>=.75 else here()
	# No dictionary hash or full atlas build on each physics/render update.
	if full or not "--qa-no-atlas-background" in OS.get_cmdline_user_args():
		if next_row>=IMAGE_SIDE and (map_tex==null or tile_center.distance_to(target)>64.):
			request_tile(target)
		elif full and not dragged and next_row<IMAGE_SIDE and pending_center.distance_to(target)>96.:
			# Supersede obsolete pan requests; each tile rebuilds from canonical state.
			request_tile(target)
		sample_rows()
	var layout:=mini_layout()
	mini_rect=layout
	if layout!=last_layout:
		last_layout=layout
		queue_redraw()
	timer+=delta
	if timer<.12:return
	timer=0.
	if not full and not game.shell.visible and not game.asag.visible and not game.lock_input:
		var p:=here()
		var cell:=Vector2i(floori(p.x/16.),floori(p.y/16.))
		var key: String="%d:%d"%[cell.x,cell.y]
		seen=game.state.world().get("atlas_seen",{})
		if (not game.is_test or "--qa-atlas" in OS.get_cmdline_user_args()) and seen.size()<4096 and not seen.has(key):
			seen[key]=true
			game.state.world()["atlas_seen"]=seen
		# The chapter HUD supplies the same resolved guidance pin via set_guidance.
	update_route()
	queue_redraw()

func update_route()->void:
	if not route_ready:return
	var goal:Variant=waypoint if manual_visible() else objective.get("at")
	if not goal is Vector2:
		route.clear()
		return
	var start:=here()
	if start.distance_to(route_start)<4. and route_goal.distance_to(goal)<.1:return
	route_start=start
	route_goal=goal
	route.clear()
	var a:=Vector2i(((start-tile_center+Vector2.ONE*HALF)/STEP).round())
	var goal_pos:Vector2=goal
	var b:=Vector2i(((goal_pos-tile_center+Vector2.ONE*HALF)/STEP).round())
	if not grid.region.has_point(a) or not grid.region.has_point(b):return
	if grid.is_point_solid(a) or grid.is_point_solid(b):return
	for point in grid.get_id_path(a,b):
		route.append(tile_center-Vector2.ONE*HALF+Vector2(point)*STEP)

func full_map_rect()->Rect2:
	return Rect2(34,84,maxf(200,size.x-290),maxf(160,size.y-155))

func full_scale()->float:
	return Overview.scale_for(full_map_rect(),zoom)

func change_zoom(factor: float,anchor: Vector2)->void:
	var old_scale:=full_scale()
	var rect:=full_map_rect()
	var world_at:=screen_to_world(anchor,rect,center,old_scale,0.0)
	zoom=clampf(zoom*factor,Overview.MIN_ZOOM,Overview.MAX_ZOOM)
	center=world_at-(anchor-rect.get_center())/full_scale()
	center=center.clamp(Vector2(-999800,-999800),Vector2(999800,999800))
	queue_redraw()

func fit_island()->void:
	center=Vector2.ZERO if game.state.occupied=="overworld" else here()
	zoom=Overview.fit_zoom(full_map_rect())
	queue_redraw()

func overview_covers(at: Vector2,step: int)->bool:
	if overview_tex==null or overview_step!=step or overview_dirty:return false
	var rect:=full_map_rect()
	var half_view:=rect.size/(2.0*full_scale())
	var displacement:Vector2=(at-overview_center).abs()
	var radius: float=float(Overview.side_for(step)-1)*step*.5
	return displacement.x+half_view.x<=radius and displacement.y+half_view.y<=radius

func update_overview()->void:
	if overview_thread.is_started() and not overview_thread.is_alive():
		var result:Variant=overview_thread.wait_to_finish()
		overview_requested.clear()
		if result is Dictionary and int(result.ticket)==overview_ticket:
			var side:int=Overview.side_for(int(result.step))
			var img:=Image.create_from_data(side,side,false,Image.FORMAT_RGB8,result.rgb)
			retire_texture(overview_tex)
			overview_tex=ImageTexture.create_from_image(img)
			overview_center=Vector2(result.center)
			overview_step=int(result.step)
			overview_dirty=false
			queue_redraw()
	if not full or overview_thread.is_started():return
	var step:=Overview.spacing_for(full_map_rect(),zoom)
	if overview_covers(center,step):return
	var quantum:=float(step*16)
	var at:=Vector2i((center/quantum).round()*quantum)
	rebuild_column_index()
	overview_ticket+=1
	overview_requested={"ticket":overview_ticket,"center":at,"step":step,"seed":game.state.seed_value,"world":game.state.occupied,"terrain":game.state.world().get("terrain",{}).duplicate(true),"columns":edited_columns.duplicate(true)}
	if overview_thread.start(Overview.bake.bind(overview_requested),Thread.PRIORITY_LOW)!=OK:
		overview_requested.clear()

func world_to_screen(p:Vector2,r:Rect2,c:Vector2,scale_value:float,angle:float)->Vector2:
	return r.get_center()+(p-c).rotated(angle)*scale_value

func screen_to_world(p:Vector2,r:Rect2,c:Vector2,scale_value:float,angle:float)->Vector2:
	return c+((p-r.get_center())/scale_value).rotated(-angle)

func print_at(p:Vector2,t:String,size_value:int=14,col:Color=Color("#e5ece3"))->void:
	draw_string(ThemeDB.fallback_font,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,size_value,col)

func panel(r:Rect2,col:Color)->void:
	draw_rect(r,col)
	draw_rect(r,Color("#648d91"),false,1.0)

func mark(r:Rect2,c:Vector2,scale_value:float,angle:float,p:Vector2,label_value:String,col:Color,kind:int,labels:bool)->void:
	var q:=world_to_screen(p,r,c,scale_value,angle)
	if not r.grow(-10.).has_point(q):return
	draw_circle(q,7.,INK)
	match kind:
		2: # refuge: roof and entrance
			draw_colored_polygon(PackedVector2Array([q+Vector2(-5,-1),q+Vector2(0,-6),q+Vector2(5,-1)]),col)
			draw_rect(Rect2(q+Vector2(-3,-1),Vector2(6,6)),col)
		3: # camp: flame
			draw_colored_polygon(PackedVector2Array([q+Vector2(0,-6),q+Vector2(4,0),q+Vector2(3,4),q+Vector2(-3,4),q+Vector2(-4,0)]),col)
		4: # workshop: workbench
			draw_line(q+Vector2(-5,-3),q+Vector2(5,-3),col,2.,true)
			draw_line(q+Vector2(-3,-2),q+Vector2(-3,5),col,2.)
			draw_line(q+Vector2(3,-2),q+Vector2(3,5),col,2.)
		5: # old arch
			draw_arc(q+Vector2(0,1),4.,PI,TAU,12,col,2.,true)
			draw_line(q+Vector2(-4,0),q+Vector2(-4,5),col,2.)
			draw_line(q+Vector2(4,0),q+Vector2(4,5),col,2.)
		0:draw_colored_polygon(PackedVector2Array([q+Vector2(0,-5),q+Vector2(5,0),q+Vector2(0,5),q+Vector2(-5,0)]),col)
		_:draw_circle(q,3.5,col)
	if labels:label_queue.append({"point":q,"text":label_value,"color":col})

func is_seen(p:Vector2)->bool:
	return seen.has("%d:%d"%[floori(p.x/16.),floori(p.y/16.)])

func draw_tile(tex:ImageTexture,origin:Vector2,spacing:float,side:int,r:Rect2,c:Vector2,scale_value:float)->void:
	var world_min:=c-r.size/(2.*scale_value)
	var src:=Rect2((world_min-origin+Vector2.ONE*(float(side-1)*spacing*.5))/spacing+Vector2.ONE*.5,r.size/(scale_value*spacing))
	var bounds:=Rect2(Vector2.ZERO,Vector2(side,side))
	var clipped:=src.intersection(bounds)
	if clipped.has_area():
		var dest:=Rect2(r.position+(clipped.position-src.position)*spacing*scale_value,clipped.size*spacing*scale_value)
		draw_texture_rect_region(tex,dest,clipped)

func render_map(r:Rect2,c:Vector2,scale_value:float,angle:float,labels:bool)->void:
	label_boxes.clear()
	label_queue.clear()
	if labels:panel(r,INK)
	else:draw_rect(r,INK)
	if labels and overview_tex!=null:
		draw_tile(overview_tex,overview_center,float(overview_step),Overview.side_for(overview_step),r,c,scale_value)
	# A newer preview must cover an older overlapping tile; a completed exact
	# tile covers its own preview. Both keep live RIDs until publication.
	if not labels or zoom>=.75 or overview_tex==null:
		if fallback_tex!=null and tile_center==fallback_center:
			draw_tile(fallback_tex,fallback_center,PREVIEW_STEP,PREVIEW_SIDE,r,c,scale_value)
		if map_tex!=null and preview_tex!=null and tile_center!=preview_center:
			draw_tile(map_tex,tile_center,IMAGE_STEP,IMAGE_SIDE,r,c,scale_value)
		if preview_tex!=null:
			draw_tile(preview_tex,preview_center,PREVIEW_STEP,PREVIEW_SIDE,r,c,scale_value)
		if map_tex!=null and (preview_tex==null or tile_center==preview_center):
			draw_tile(map_tex,tile_center,IMAGE_STEP,IMAGE_SIDE,r,c,scale_value)
	# Fog uses surveyed cells. It is an exploration overlay, not geometry.
	var lo:=c-r.size/(2.*scale_value)
	var hi:=c+r.size/(2.*scale_value)
	if labels and zoom<.75:
		# Regional fog is bounded by discovered sectors, not every visible 16 m cell.
		draw_rect(r,Color(.025,.055,.07,.24))
		for key: String in seen:
			var parts:=key.split(":")
			if parts.size()!=2:continue
			var p:=Vector2(int(parts[0]),int(parts[1]))*16.0
			var rr:=Rect2(world_to_screen(p,r,c,scale_value,0.0),Vector2.ONE*16.0*scale_value).intersection(r)
			if rr.has_area():draw_rect(rr,Color(.75,.90,.72,.16))
		var grid_step:float=64.0 if zoom>=.25 else (128.0 if zoom>=.125 else (256.0 if zoom>=.0625 else (512.0 if zoom>=.03125 else 1024.0)))
		for x: int in range(floori(lo.x/grid_step),ceili(hi.x/grid_step)):
			var px:float=world_to_screen(Vector2(x*grid_step,c.y),r,c,scale_value,0.0).x
			if px>=r.position.x and px<=r.end.x:draw_line(Vector2(px,r.position.y),Vector2(px,r.end.y),Color(.65,.82,.8,.09),1.0)
		for z: int in range(floori(lo.y/grid_step),ceili(hi.y/grid_step)):
			var py:float=world_to_screen(Vector2(c.x,z*grid_step),r,c,scale_value,0.0).y
			if py>=r.position.y and py<=r.end.y:draw_line(Vector2(r.position.x,py),Vector2(r.end.x,py),Color(.65,.82,.8,.09),1.0)
	else:
		for z in range(floori(lo.y/16.),ceili(hi.y/16.)):
			for x in range(floori(lo.x/16.),ceili(hi.x/16.)):
				var p:=Vector2(x,z)*16.
				var rr:=Rect2(world_to_screen(p,r,c,scale_value,0.),Vector2.ONE*16.*scale_value).intersection(r)
				if rr.has_area():
					if not is_seen(p+Vector2.ONE*8.):draw_rect(rr,Color(.025,.055,.07,.31))
					draw_rect(rr,Color(.65,.82,.8,.07),false,1.)
	if game.state.occupied=="overworld":
		if show_landmarks:
			mark(r,c,scale_value,0.,Vector2(-2,-1),"Refuge",MINT,2,labels)
			mark(r,c,scale_value,0.,game.GATE,"Old arch",GOLD,5,labels)
			var camp:bool=game.state.world().buildings.has("camp")
			var bench:bool=game.state.world().buildings.has("bench")
			if camp and bench and scale_value<25.:
				mark(r,c,scale_value,0.,Vector2(2.5,1),"Camp / workshop",MINT,3,labels)
			else:
				if camp:mark(r,c,scale_value,0.,Vector2(2,1),"Camp",MINT,3,labels)
				if bench:mark(r,c,scale_value,0.,Vector2(3,1),"Workshop",GOLD,4,labels)
		if show_landmarks:
			for cave:Dictionary in game.state.caves():
				var entrance:Vector2=cave.entrance
				if is_seen(entrance):mark(r,c,scale_value,0.,entrance,"Cave entrance",Color("#c5b394"),0,labels)
		if show_resources:
			for i in range(game.STARTER.size()):
				var e:Array=game.STARTER[i]
				var p:=Vector2(e[0],e[1])
				if is_seen(p) and game.state.tick>=int(game.state.world().removed.get("starter-%d"%i,-1)):
					mark(r,c,scale_value,0.,p,str(e[2]).capitalize(),Color("#c5d8a0"),1,false)
	var goal:Variant=waypoint if manual_visible() else objective.get("at")
	var player_screen:=world_to_screen(here(),r,c,scale_value,0.)
	if goal is Vector2:
		var g:=world_to_screen(goal,r,c,scale_value,0.).clamp(r.position+Vector2.ONE*10.,r.end-Vector2.ONE*10.)
		if route.size()>1:
			for i in range(1,route.size()):
				var a:=world_to_screen(route[i-1],r,c,scale_value,0.)
				var b:=world_to_screen(route[i],r,c,scale_value,0.)
				if r.has_point(a) and r.has_point(b):draw_line(a,b,GOLD,2.5,true)
		elif r.has_point(player_screen):
			draw_dashed_line(player_screen,g,GOLD,2.,8.)
		draw_circle(g,9.,INK);draw_arc(g,8.,0.,TAU,24,GOLD,2.,true)
		if labels:label_queue.push_front({"point":g,"text":"Waypoint" if manual_visible() else str(objective.get("title","Objective")),"color":GOLD})
	if r.grow(-12.).has_point(player_screen):
		var heading:Vector3=-game.yaw.global_basis.z
		var a:=atan2(heading.z,heading.x)+PI/2.
		var triangle:=PackedVector2Array()
		for v in [Vector2(0,-12),Vector2(7,9),Vector2(0,5),Vector2(-7,9)]:triangle.append(player_screen+v.rotated(a))
		draw_circle(player_screen,14.,INK);draw_colored_polygon(triangle,MINT)
	if labels:
		label_boxes.append(Rect2(player_screen-Vector2.ONE*18.,Vector2.ONE*36.))
		for entry in label_queue:
			var q:Vector2=entry.point
			label_boxes.append(Rect2(q-Vector2.ONE*10.,Vector2.ONE*20.))
		for entry in label_queue:place_label(r,entry)
	print_at(r.position+Vector2(10,19) if labels else r.get_center()+Vector2(-5,-r.size.y*.5+19),"N" if not labels else "N ↑",13,MINT)
	var scale_m:=5.0
	for candidate: float in [5.0,10.0,20.0,50.0,100.0,200.0,500.0,1000.0]:
		scale_m=candidate
		if candidate*scale_value>=60.0:break
	var p0:=r.end-Vector2(12.+scale_m*scale_value,16.) if labels else r.get_center()+Vector2(-scale_m*scale_value*.5,r.size.y*.5-29.)
	draw_line(p0,p0+Vector2(scale_m*scale_value,0),Color.WHITE,2.)
	print_at(p0-Vector2(0,5),"%d m"%int(scale_m),11)

func place_label(r:Rect2,entry:Dictionary)->void:
	var q:Vector2=entry.point
	var caption:String=str(entry.text)
	if caption.length()>28:caption=caption.left(25)+"..."
	var w:float=ThemeDB.fallback_font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+12.
	for offset:Vector2 in [Vector2(14,-10),Vector2(-w-14,-10),Vector2(-w*.5,14),Vector2(-w*.5,-35),Vector2(14,15),Vector2(-w-14,15)]:
		var rect:=Rect2(q+offset,Vector2(w,21.))
		if not r.grow(-5.).encloses(rect):continue
		var available:=true
		for occupied in label_boxes:
			if occupied.grow(3.).intersects(rect):available=false;break
		if not available:continue
		label_boxes.append(rect)
		draw_line(q,rect.get_center(),Color("#acc3b9"),1.,true)
		draw_rect(rect,Color("#122b33"))
		print_at(rect.position+Vector2(6,15),caption,13,entry.color)
		return

func mini_layout()->Rect2:
	if full or not active() or game.shell.visible or game.asag.visible:return Rect2()
	var hud:Control=game.hud
	if not is_instance_valid(hud):return Rect2()
	var blockers:Array[Rect2]=[]
	for item in [hud.harvest_panel,hud.action_panel,hud.pickup_panel,hud.build_palette,hud.kit_panel,hud.controls_group,hud.tool_panel,hud.mission_box,hud.vital_panel,hud.breath_panel,hud.vital_warning_panel,hud.wildlife_card]:
		if is_instance_valid(item) and item.is_visible_in_tree():
			var global_rect:Rect2=item.get_global_rect()
			var local_origin:Vector2=get_global_transform().affine_inverse()*global_rect.position
			blockers.append(Rect2(local_origin,global_rect.size).grow(8.))
	for diameter:float in [202.,168.,140.]:
		for top:float in [24.,210.,250.,300.]:
			var candidate:=Rect2(size.x-diameter-24.,top,diameter,diameter)
			var reserved:=Rect2(candidate.position,candidate.size+Vector2(0,43.))
			if not Rect2(Vector2.ZERO,size).grow(-12.).encloses(reserved):continue
			var available:=true
			for block in blockers:
				if reserved.intersects(block):available=false;break
			if available:return candidate
	return Rect2()

func _draw()->void:
	if not is_instance_valid(game) or not active() or size.x<1. or size.y<1.:return
	if full:
		mask_material.set_shader_parameter("enabled",false)
		draw_rect(Rect2(Vector2.ZERO,size),Color("#101e25"))
		print_at(Vector2(34,44),"W I L D H A V E N   /   FIELD ATLAS",22,MINT)
		print_at(Vector2(34,67),"CHAPTER I    •    %s    •    SURVEYED TERRAIN"%str(game.state.occupied).to_upper(),13)
		map_rect=full_map_rect()
		render_map(map_rect,center,full_scale(),0.,true)
		var side:=Vector2(map_rect.end.x+22,110)
		print_at(side,"NAVIGATION",17,MINT)
		print_at(side+Vector2(0,34),"◆  Landmark",14)
		print_at(side+Vector2(0,60),"◉  Waypoint",14,GOLD)
		print_at(side+Vector2(0,86),"•  Resource",14)
		print_at(side+Vector2(0,128),"R   Center on Anfa",13)
		print_at(side+Vector2(0,151),"F   Toggle resources",13)
		print_at(side+Vector2(0,174),"L   Toggle landmarks",13)
		print_at(side+Vector2(0,197),"C   Clear waypoint",13)
		print_at(side+Vector2(0,220),"O   Island / P   Ocean",13)
		print_at(side+Vector2(0,242),"TAB / ESC   Close",13)
		print_at(side+Vector2(0,265),"Surveyed: %d sectors"%seen.size(),13,MINT)
		var destination:Variant=waypoint if manual_visible() else objective.get("at")
		if destination is Vector2:
			print_at(side+Vector2(0,295),"TRACKING  "+display_distance(destination),15,GOLD)
			print_at(side+Vector2(0,317),"Terrain route" if route.size()>1 else "Bearing only",12,GOLD)
		else:print_at(side+Vector2(0,295),"No tracked destination",12,GOLD)
		print_at(side+Vector2(0,339),"Local obstacles unverified",12)
		if zoom<.75:
			print_at(side+Vector2(0,361),"Regional terrain" if overview_covers(center,Overview.spacing_for(map_rect,zoom)) else "Loading regional map…",12,MINT)
		elif not route_ready:
			print_at(side+Vector2(0,361),"Preview • refining terrain" if preview_tex!=null else "Surveying terrain…",12,MINT)
		print_at(side+Vector2(0,386),"View: %d m across"%roundi(map_rect.size.x/full_scale()),12,MINT)
		print_at(Vector2(34,size.y-25),"Drag / arrows: pan   •   Wheel / +/-: zoom   •   Click: waypoint   •   Solid: terrain estimate   •   Dashed: bearing only",13)
	elif not game.shell.visible and not game.asag.visible:
		mini_rect=mini_layout()
		if not mini_rect.has_area():return
		mask_material.set_shader_parameter("enabled",true)
		mask_material.set_shader_parameter("center_uv",mini_rect.get_center()/size)
		mask_material.set_shader_parameter("radius_uv",mini_rect.size*.5/size)
		render_map(mini_rect,here(),3.2*mini_rect.size.x/202.,0.,false)
		draw_arc(mini_rect.get_center(),mini_rect.size.x*.5-1.,0.,TAU,96,Color("#101e25"),3.,true)
		draw_arc(mini_rect.get_center(),mini_rect.size.x*.5-3.,0.,TAU,96,MINT,1.6,true)
		print_at(mini_rect.position+Vector2(12,mini_rect.size.y+18),"TAB / ↓  ATLAS   •   Alt + click",12,MINT)
		if manual_visible():
			print_at(mini_rect.position+Vector2(12,mini_rect.size.y+36),"WAYPOINT  "+display_distance(waypoint),13,GOLD)
		elif objective.get("at") is Vector2:
			var distance_text:String="  "+display_distance(objective.at)
			var goal_name:String=str(objective.get("title","Objective")).split(" • ")[0]
			var max_width:float=mini_rect.size.x-18.
			while goal_name.length()>1 and ThemeDB.fallback_font.get_string_size(goal_name+distance_text,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x>max_width:
				goal_name=goal_name.left(goal_name.length()-1)
			print_at(mini_rect.position+Vector2(8,mini_rect.size.y+36),goal_name+distance_text,12,GOLD)

func set_waypoint(p:Vector2)->void:
	waypoint=p.clamp(Vector2(-999800,-999800),Vector2(999800,999800))
	has_waypoint=true
	game.state.world()["atlas_waypoint"]=[waypoint.x,waypoint.y]
	route.clear()
	route_start=Vector2(INF,INF)

func clear_waypoint()->void:
	has_waypoint=false
	game.state.world().erase("atlas_waypoint")
	route.clear()
	route_start=Vector2(INF,INF)

func map_input(event:InputEvent)->bool:
	if not full:return false
	if event is InputEventKey and event.pressed and not event.echo:
		var k:int=event.physical_keycode if event.physical_keycode!=0 else event.keycode
		match k:
			KEY_ESCAPE,KEY_TAB:close_map()
			KEY_R:center=here()
			KEY_F:show_resources=not show_resources
			KEY_L:show_landmarks=not show_landmarks
			KEY_C:clear_waypoint()
			KEY_O:fit_island()
			KEY_P:
				center=Overview.WorldLandforms.OVERVIEW_CENTER if game.state.occupied=="overworld" else Vector2.ZERO
				zoom=Overview.fit_archipelago_zoom(full_map_rect()) if game.state.occupied=="overworld" else .015625
			KEY_EQUAL,KEY_KP_ADD:change_zoom(1.25,full_map_rect().get_center())
			KEY_MINUS,KEY_KP_SUBTRACT:change_zoom(1.0/1.25,full_map_rect().get_center())
			KEY_UP:center.y-=12./zoom
			KEY_DOWN:center.y+=12./zoom
			KEY_LEFT:center.x-=12./zoom
			KEY_RIGHT:center.x+=12./zoom
		queue_redraw()
		return true
	if event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_B,JOY_BUTTON_START,JOY_BUTTON_DPAD_DOWN:close_map()
			JOY_BUTTON_A:set_waypoint(center)
			JOY_BUTTON_Y:clear_waypoint()
			JOY_BUTTON_LEFT_SHOULDER:change_zoom(1.0/1.25,full_map_rect().get_center())
			JOY_BUTTON_RIGHT_SHOULDER:change_zoom(1.25,full_map_rect().get_center())
			JOY_BUTTON_DPAD_LEFT:center.x-=12./zoom
			JOY_BUTTON_DPAD_RIGHT:center.x+=12./zoom
			JOY_BUTTON_DPAD_UP:center=here()
		queue_redraw();return true
	if event is InputEventMouseButton:
		var p:Vector2=event.position
		if event.button_index==MOUSE_BUTTON_LEFT:
			if event.pressed and map_rect.has_point(p):
				dragged=true;drag_distance=0.;drag_start=p;last_mouse=p
			elif not event.pressed and dragged:
				dragged=false
				if drag_distance<6. and map_rect.has_point(p):
					set_waypoint(screen_to_world(p,map_rect,center,full_scale(),0.))
		elif event.pressed and map_rect.has_point(p):
			if event.button_index==MOUSE_BUTTON_WHEEL_UP:change_zoom(1.2,p)
			elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:change_zoom(1.0/1.2,p)
		queue_redraw();return true
	if event is InputEventMouseMotion and dragged:
		var d:Vector2=event.position-last_mouse
		drag_distance+=d.length()
		center-=d/full_scale()
		last_mouse=event.position
		queue_redraw()
	return true
