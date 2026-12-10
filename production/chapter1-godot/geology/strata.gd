extends RefCounted
## Seed-derived lithology, localized mineralization and finite natural cave passages.
const Land=preload("res://frontier/world_landforms.gd")
const Vertical=preload("res://physics/vertical_terrain.gd")
const RAW: Array[String]=["iron_ore","copper_ore","tin_ore","bauxite","coal","sulfur","limestone","clay","quartz"]
const LABELS={"iron_ore":"Iron ore (hematite-rich)","copper_ore":"Copper ore","tin_ore":"Tin ore (cassiterite-bearing)","bauxite":"Bauxite","coal":"Coal","sulfur":"Native sulfur","limestone":"Limestone","clay":"Clay","quartz":"Quartz","stone":"Host rock","granite":"Granite","basalt":"Basalt","sandstone":"Sandstone","shale":"Shale","soil":"Regolith"}
const COLORS={"iron_ore":"#a75b45","copper_ore":"#68a28a","tin_ore":"#9997a2","bauxite":"#be8055","coal":"#36343a","sulfur":"#cfb854","limestone":"#c2bca5","clay":"#a97159","quartz":"#d5d7d6","granite":"#a99a92","basalt":"#525d68","sandstone":"#ad9875","shale":"#6e727b","soil":"#88735c"}
const CAVE_RADIUS:=3.2
const CHAMBER_RADIUS:=4.3

static func enabled(x:int,z:int,world:String)->bool:
	return world=="overworld" and float(x)*float(x)+float(z)*float(z)>80.0*80.0

static func sample(p:Vector3i,surface:float,seed_id:int,world:String)->Dictionary:
	var depth:=surface-float(p.y)
	if not enabled(p.x,p.z,world):return {"host":"stone","ore":"","depth":depth}
	var x:=float(p.x)
	var z:=float(p.z)
	var y:=float(p.y)
	var province:=Land.noise(x,z,seed_id+341,92.0)
	var band:=depth+4.2*Land.noise(x,z,seed_id+761,37.0)
	var host:="granite"
	if depth<1.4:host="soil"
	elif province<-.29:host="basalt"
	elif band<8.0:host="sandstone"
	elif band<16.0:host="limestone"
	elif band<26.0:host="shale"
	var ore:=""
	# Correlated strike/dip coordinates: deposits are finite clusters rather than
	# independent random voxel loot. These are gameplay analogues, not ore assays.
	var strike:=Land.noise(x+y*.72,z-y*.37,seed_id+1901,13.0)
	var patch:=Land.noise(x-y*.31,z+y*.61,seed_id+2309,29.0)
	var lens:=Land.noise(x+z*.19,y+z*.27,seed_id+2903,8.0)
	if depth>=2.0:
		if host=="soil" or (band<5.0 and patch>.58):ore="clay"
		elif host=="limestone" and patch>.46 and absf(strike)<.45:ore="limestone"
		elif host=="shale" and patch<-.35 and absf(fposmod(band,12.0)-6.0)<1.8:ore="coal"
		elif patch>.28 and absf(strike)<.15 and lens>.05:
			ore="iron_ore" if province<.18 else "copper_ore"
		elif patch<-.30 and absf(strike)<.18 and lens<-.12:
			ore="tin_ore" if province>.0 else "quartz"
		elif province>.32 and band<12.0 and patch>.48:ore="bauxite"
		elif host=="basalt" and lens>.57 and patch>.19:ore="sulfur"
	return {"host":host,"ore":ore,"depth":depth}

static func label(id:String)->String:
	return str(LABELS.get(id,id.capitalize()))

static func color(id:String)->Color:
	return Color(str(COLORS.get(id,"#77736b")))

static func cave_layout(seed_id:int,world:String)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if world!="overworld":return result
	# One candidate passage per island, accepted only when sampled terrain gives
	# a daylight entrance and a buried chamber. Never create a flooded cave.
	for id:int in range(Land.SHAPES.size()):
		var shape:Array=Land.SHAPES[id]
		var center:=Vector2(float(shape[0]),float(shape[1]))
		var rx:float=shape[2]
		var rz:float=shape[3]
		var axis:=Vector2(float(shape[4]),float(shape[5]))
		var side:=Vector2(-axis.y,axis.x)
		var selected:Dictionary={}
		for attempt:int in range(16):
			var angle:=float(posmod(attempt+seed_id+id*3,8))*TAU/8.0
			var fraction:=.72 if attempt<8 else .59
			var anchor:=center+(axis*cos(angle)*rx+side*sin(angle)*rz)*fraction
			if anchor.length()<105.0:continue
			var inward:Vector2=(center-anchor).normalized()
			var outer:=anchor-inward*18.0
			var inner:=anchor+inward*30.0
			var bend:=inner+Vector2(-inward.y,inward.x)*7.0
			var level:=floorf(Land.height(roundi(anchor.x),roundi(anchor.y),seed_id,world))+1.0
			if level<12.0 or level>490.0:continue
			var outside:=Land.height(roundi(outer.x),roundi(outer.y),seed_id,world)
			var roof:=Land.height(roundi(inner.x),roundi(inner.y),seed_id,world)
			var chamber_roof:=Land.height(roundi(bend.x),roundi(bend.y),seed_id,world)
			if outside>level-2.0 or roof<level+6.5 or chamber_roof<level+6.5:continue
			var a:=Vector3(outer.x,level,outer.y)
			var bb:=Vector3(inner.x,level,inner.y)
			var cc:=Vector3(bend.x,level-.35,bend.y)
			var low:=Vector2(minf(outer.x,minf(inner.x,bend.x)),minf(outer.y,minf(inner.y,bend.y)))-Vector2.ONE*6.0
			var high:=Vector2(maxf(outer.x,maxf(inner.x,bend.x)),maxf(outer.y,maxf(inner.y,bend.y)))+Vector2.ONE*6.0
			selected={"id":id,"a":a,"b":bb,"c":cc,"entrance":anchor,"rect":Rect2(low,high-low),"low":floori(level-6.0),"high":ceili(level+6.0)}
			break
		if not selected.is_empty():result.append(selected)
	return result

static func intersecting(caves:Array[Dictionary],start:Vector2i,width:int)->Array[Dictionary]:
	var found:Array[Dictionary]=[]
	var area:=Rect2(Vector2(start)-Vector2.ONE,Vector2.ONE*(width+2))
	for cave:Dictionary in caves:
		var bounds:Rect2=cave.rect
		if bounds.intersects(area,true):found.append(cave)
	return found

static func segment_distance(p:Vector3,a:Vector3,b:Vector3)->float:
	var ab:=b-a
	return p.distance_to(a+ab*clampf((p-a).dot(ab)/maxf(.0001,ab.length_squared()),0.0,1.0))

static func density(p:Vector3i,base:float,caves:Array[Dictionary])->float:
	var value:=base
	for cave:Dictionary in caves:
		if p.y<int(cave.low) or p.y>int(cave.high):continue
		var bounds:Rect2=cave.rect
		if not bounds.has_point(Vector2(p.x,p.z)):continue
		var a:Vector3=cave.a
		var bb:Vector3=cave.b
		var cc:Vector3=cave.c
		var v:=Vector3(p)
		var void_distance:=minf(segment_distance(v,a,bb)-CAVE_RADIUS,segment_distance(v,bb,cc)-CAVE_RADIUS)
		void_distance=minf(void_distance,v.distance_to(cc)-CHAMBER_RADIUS)
		value=minf(value,void_distance)
	return -.0001 if absf(value)<.0001 else value

# The map represents the top solid-air intersection, not the underground floor
# hidden by an intact roof. Only reconstruct columns close to a natural opening
# or with edits; ordinary ocean and mountain samples take the fast path.
static func affects_surface(at:Vector2i,base:float,caves:Array[Dictionary])->bool:
	for cave:Dictionary in caves:
		var bounds:Rect2=cave.rect
		if bounds.has_point(Vector2(at)) and base>=float(cave.low)-1.0 and base<=float(cave.high)+1.0:return true
	return false

static func column_surface(at:Vector2i,base:float,column:Dictionary,caves:Array[Dictionary])->float:
	if column.is_empty() and not affects_surface(at,base,caves):return base
	var local:Array[Dictionary]=[]
	for cave:Dictionary in caves:
		var bounds:Rect2=cave.rect
		if bounds.has_point(Vector2(at)):local.append(cave)
	if local.is_empty():return Vertical.surface(base,column)
	var start:=mini(Vertical.MAX_Y-1,maxi(Vertical.LEGACY_TOP-1,ceili(base)))
	for y:int in range(start,Vertical.MIN_Y-1,-1):
		var a:float=column.get(y,density(Vector3i(at.x,y,at.y),base-float(y),local))
		var bb:float=column.get(y+1,density(Vector3i(at.x,y+1,at.y),base-float(y+1),local))
		if absf(a)<.0001:a=-.0001
		if absf(bb)<.0001:bb=-.0001
		if a>0.0 and bb<=0.0:return float(y)+a/(a-bb)
	return float(Vertical.MIN_Y)
