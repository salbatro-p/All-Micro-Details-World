extends SceneTree
const Overview=preload("res://presentation/atlas_overview_worker.gd")
const Geology=preload("res://geology/strata.gd")
const State=preload("res://state.gd")
func _initialize()->void:
	var failures:Array[String]=[]
	var rect:=Rect2(34,84,990,565)
	var s:=Overview.scale_for(rect,Overview.MIN_ZOOM)
	if absf(rect.size.x/s-65536.0)>.01:failures.append("wide span")
	var fit:=Overview.scale_for(rect,Overview.fit_zoom(rect))
	if minf(rect.size.x,rect.size.y)/fit<1429.0:failures.append("island fit")
	for z:float in [Overview.MIN_ZOOM,.0078125,.015625,.03125,.0625,.125,.25,.5,1.0,8.0]:
		var step:int=Overview.spacing_for(rect,z)
		if step*float(Overview.side_for(step)-1)<maxf(rect.size.x,rect.size.y)/Overview.scale_for(rect,z)*1.35:failures.append("overview coverage")
		var half_span:float=float(Overview.side_for(step)-1)*step*.5
		if half_span<maxf(rect.size.x,rect.size.y)/Overview.scale_for(rect,z)*.5+step*8.0:failures.append("pan rounding margin")
	var whole:=Overview.scale_for(rect,Overview.fit_archipelago_zoom(rect))
	if rect.size.y/whole<Overview.WorldLandforms.OVERVIEW_EXTENT.y-1.0:failures.append("archipelago fit")
	var state:=State.new()
	state.start(8063)
	state.world().terrain["120:80"]=1.0
	for p:Vector2i in [Vector2i.ZERO,Vector2i(120,80),Vector2i(-180,20),Vector2i(300,300)]:
		if absf(Overview.sample(p.x,p.y,state.seed_value,state.occupied,state.world().terrain,{})-Geology.column_surface(p,state.height(p.x,p.y,state.occupied),{},state.caves()))>.0001:failures.append("canonical height")
	var data:=Overview.bake({"ticket":1,"center":Vector2i.ZERO,"step":8,"seed":8063,"world":"overworld","terrain":{},"columns":{}})
	if data.side!=513 or data.rgb.size()!=513*513*3:failures.append("regional image bytes")
	var wide:=Overview.bake({"ticket":2,"center":Vector2i(384,-384),"step":48,"seed":8063,"world":"overworld","terrain":{},"columns":{}})
	if wide.side!=513 or wide.rgb.size()!=513*513*3:failures.append("maximum zoom image bytes")
	print("ATLAS_OVERVIEW failures=",failures)
	quit(0 if failures.is_empty() else 1)
