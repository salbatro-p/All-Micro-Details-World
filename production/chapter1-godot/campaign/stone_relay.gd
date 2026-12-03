extends Node3D
## Optional First Shore salvage station; no account or objective gate.
const Art=preload("res://presentation/art.gd")
const Solid=preload("res://physics/world_solids.gd")
const Build=preload("res://construction/build_ledger.gd")
const CACHE_ID:=preload("res://expedition/relay_field_chart.gd").CACHE_ID
const PAD:=Vector2(10,-6)
const LANDING:=Vector2(10,-8.54)
const ENTRY:=Vector2(10,-2.62)
const SIDE_END:=Vector2(15.65,-8.54)
var game: Node3D
var pad_y: float
var top: float
var low: float
var crate: Node3D
var marker: Label3D

func setup(host: Node3D) -> void:
	game=host

	var soil: float=game.ground(PAD.x,PAD.y)
	for x: float in [-1.08,0.0,1.08]:
		for z: float in [-1.05,0.0,1.45]:
			soil=maxf(soil,game.ground(PAD.x+x,PAD.y+z))
	pad_y=ceilf((soil+.07)*4.0)*.25-.04
	top=pad_y+.92
	low=game.ground(SIDE_END.x,SIDE_END.y)-.06
	if absf(top-low)>3.45:
		hide()
		return
	for r: Dictionary in Build.existing(game.state).values():
		# Preserve player builds from before the landmark existed.
		if not permits_build(r):
			hide()
			return
	var foundation:=Solid.body(self,"RampFooting")
	foundation.collision_layer|=32
	stone(foundation,Vector3(PAD.x,pad_y-.56,-5.96),Vector3(2.22,1.12,2.98),"#657873")
	var shelf:=Solid.body(self,"RelayPlatform")
	stone(shelf,Vector3(LANDING.x,top-1.4,LANDING.y),Vector3(2.30,2.8,2.82),"#475e5a")
	stone(shelf,Vector3(LANDING.x,top-.095,LANDING.y),Vector3(2.32,.19,2.84),"#718c80")
	# A longer exposed route along the remaining service walkway.
	var side:=Solid.body(self,"ServiceWalk")
	var length:=SIDE_END.x-11.12
	var angle:=atan2(low-top,length)
	var offset:=Vector3(-sin(angle),cos(angle),0)*.12
	var center:=Vector3((11.12+SIDE_END.x)*.5,(top+low)*.5,LANDING.y)-offset
	var size:=Vector3(Vector2(length,low-top).length()+.09,.24,1.30)
	var collider:=Solid.box(side,center,size)
	var slab:=Art.box(side,center,size,"#627c70")
	collider.rotation.z=angle
	slab.rotation.z=angle
	for x: float in [12.20,14.13]:
		var base: float=game.ground(x,LANDING.y)-.15
		var deck:=lerpf(top,low,(x-11.12)/length)-.14
		var rise: float=deck-base
		if rise>.27:
			stone(side,Vector3(x,(deck+base)*.5,LANDING.y),Vector3(.43,rise,.64),"#526b62")
	Art.box(self,Vector3(9.03,top+.24,-9.76),Vector3(.29,.49,.25),"#d6b77a")
	Art.box(self,Vector3(10.98,top+.24,-9.76),Vector3(.29,.49,.25),"#d6b77a")
	for x: float in [9.12,10.88]:
		Art.box(self,Vector3(x,pad_y+.012,-5.95),Vector3(.075,.024,2.50),"#d6b77a")
	crate=Node3D.new()
	add_child(crate)
	Art.box(crate,Vector3(10,top+.21,-8.86),Vector3(.76,.42,.47),"#a0754e")
	for x: float in [9.77,10.23]:
		Art.box(crate,Vector3(x,top+.225,-8.86),Vector3(.055,.47,.49),"#46595a")
	Art.box(crate,Vector3(10,top+.30,-8.61),Vector3(.22,.12,.04),"#d8ad70")
	marker=Label3D.new()
	marker.text="STONE RELAY"
	marker.position=Vector3(10,top+1.04,-9.55)
	marker.font_size=33
	marker.outline_size=7
	marker.pixel_size=.006
	marker.modulate=Color("#eed7ac")
	add_child(marker)
	crate.visible=not taken()

func stone(body: StaticBody3D,at: Vector3,dimensions: Vector3,tone: String) -> void:
	Solid.box(body,at,dimensions)
	Art.box(body,at,dimensions,tone)

func clearance(at: Vector2) -> bool:
	return visible and at.x>8.45 and at.x<16.37 and at.y>-10.3 and at.y<-3.7

# A pre-relay checkpoint might have been standing where the new geometry now sits.
func safe_resume(where: Vector3) -> Vector3:
	if not visible:
		return where
	var floor_y:=-INF
	if absf(where.x-PAD.x)<1.12 and absf(where.z+5.96)<1.48:
		floor_y=pad_y
	if absf(where.x-LANDING.x)<1.17 and absf(where.z-LANDING.y)<1.42:
		floor_y=top
	if where.x>=11.11 and where.x<=SIDE_END.x and absf(where.z-LANDING.y)<.66:
		floor_y=lerpf(top,low,(where.x-11.12)/(SIDE_END.x-11.12))
	if where.y<floor_y and where.y>=game.ground(where.x,where.z)-.40:
		where.y=floor_y+.04
	return where

func permits_build(r: Dictionary) -> bool:
	if not visible:
		return true
	var p:=Build.origin(r)
	if p.x<8.0 or p.x>16.65 or p.z<-10.7 or p.z>-4.1:
		return true
	return r.kind=="ramp" and r.rot==0 and Vector2(p.x,p.z)==PAD and roundi((pad_y+.04)*4.0)==int(r.y)

func taken() -> bool:
	return game.state.world().removed.has(CACHE_ID)

func at_cache(feet: Vector3) -> bool:
	return visible and absf(feet.y-top)<.28 and absf(feet.x-LANDING.x)<.9 and absf(feet.z-LANDING.y)<1.04

func prompt(feet: Vector3) -> String:
	if not visible or taken():
		return ""
	if at_cache(feet):
		return "Recover field supplies"
	if Vector2(feet.x,feet.z).distance_to(PAD)<5.0:
		var ramp_key:=Build.key(5,-3,roundi((pad_y+.04)*4.0))
		var ramp: Dictionary=Build.existing(game.state).get(ramp_key,{})
		return "Stone Relay | Walk up your ramp" if ramp.get("kind","")=="ramp" and ramp.get("rot",-1)==0 else "Stone Relay | Build a ramp or take the east walkway"
	return ""

func interact(feet: Vector3) -> String:
	if not at_cache(feet) or taken():
		return ""
	if not game.state.collect(CACHE_ID,"stone",3):
		return ""
	game.state.add("wood",4)
	crate.hide()
	return "4 wood, 3 stone and a field chart. Open your Field Kit to read it."
