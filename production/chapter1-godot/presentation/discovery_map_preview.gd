extends Control
## Local survey preview from the same seeded height function as the world.
const N:=65
const RANGE:=64.0
var terrain:Texture2D
var center:=Vector2.ZERO
var target:Variant=null
var survey_rect:=Rect2()
func configure(state:RefCounted,here:Vector3)->void:
	center=Vector2(here.x,here.z)
	custom_minimum_size=Vector2(180,142)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var image:=Image.create(N,N,false,Image.FORMAT_RGB8)
	var heights:=PackedFloat32Array()
	heights.resize(N*N)
	for z:int in range(N):
		for x:int in range(N):
			var at:=center+(Vector2(x,z)/float(N-1)*2.0-Vector2.ONE)*RANGE
			heights[z*N+x]=state.height(roundi(at.x),roundi(at.y),state.occupied)
	for z:int in range(N):
		for x:int in range(N):
			var y:=heights[z*N+x]
			var col:=Color("#276b79")
			if y>.15:
				col=Color("#b9a676").lerp(Color("#587846"),smoothstep(.3,5.0,y))
				col=col.lerp(Color("#888b83"),smoothstep(20.0,160.0,y))
				col=col.lerp(Color("#e0ddce"),smoothstep(160.0,300.0,y))
				var dx:float=heights[z*N+mini(x+1,N-1)]-heights[z*N+maxi(x-1,0)]
				var dz:float=heights[mini(z+1,N-1)*N+x]-heights[maxi(z-1,0)*N+x]
				var normal:=Vector3(-dx/(4.0*RANGE/float(N-1)),1.0,-dz/(4.0*RANGE/float(N-1))).normalized()
				var sun:=Vector3(-.60,.66,-.45).normalized()
				var shade:=clampf((normal.dot(sun)-sun.y)*.66,-.36,.22)
				col=col.lightened(shade) if shade>=0.0 else col.darkened(-shade)
				var next_h:float=heights[z*N+mini(x+1,N-1)]
				var south_h:float=heights[mini(z+1,N-1)*N+x]
				if y>8.0 and (floori(y/10.0)!=floori(next_h/10.0) or floori(y/10.0)!=floori(south_h/10.0)):col=col.darkened(.18)
			image.set_pixel(x,z,col)
	terrain=ImageTexture.create_from_image(image)
	queue_redraw()

func set_target(at:Variant)->void:
	target=at
	queue_redraw()

func _draw()->void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("#101c20"))
	var side:=minf(size.x,size.y)
	var rect:=Rect2((size-Vector2.ONE*side)*.5,Vector2.ONE*side)
	survey_rect=rect
	if terrain!=null:draw_texture_rect(terrain,rect,false)
	for i:int in range(1,4):
		var offset:=side*i/4.0
		draw_line(rect.position+Vector2(offset,0),rect.position+Vector2(offset,side),Color(1,1,1,.06))
		draw_line(rect.position+Vector2(0,offset),rect.position+Vector2(side,offset),Color(1,1,1,.06))
	draw_rect(rect,Color("#a78b58"),false,1.0)
	var p:=rect.get_center()
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-8),p+Vector2(6,6),p+Vector2(0,3),p+Vector2(-6,6)]),Color("#9deed6"))
	if target is Vector2:
		var delta:Vector2=(target-center)/RANGE
		if absf(delta.x)<=1.0 and absf(delta.y)<=1.0:
			var pin:=p+delta*side*.5
			draw_line(p,pin,Color(.93,.76,.45,.66),1.0,true)
			draw_circle(pin,15,Color(.93,.65,.27,.16))
			draw_circle(pin,10,Color("#c9974e"),false,2.0,true)
			draw_circle(pin,3,Color("#f3d297"))
		else:
			var pin:=p+delta.normalized()*side*.43
			draw_circle(pin,5,Color("#c9974e"))
	var compass:=rect.position+Vector2(side-25,25)
	var gold:=Color("#e6c98b")
	draw_circle(compass,14,Color("#13262b"))
	draw_circle(compass,13,gold,false,1.0,true)
	draw_colored_polygon(PackedVector2Array([compass+Vector2(0,-12),compass+Vector2(4,3),compass,compass+Vector2(-4,3)]),gold)
	draw_line(compass+Vector2(-10,0),compass+Vector2(10,0),gold,1.0,true)
	draw_string(ThemeDB.fallback_font,compass+Vector2(-4,-16),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,11,gold)
	var start:=rect.position+Vector2(9,side-21)
	var finish:=start+Vector2(side*.25,0)
	draw_line(start,finish,Color("#fff3d1"),2.0)
	draw_line(start-Vector2(0,3),start+Vector2(0,3),Color("#fff3d1"))
	draw_line(finish-Vector2(0,3),finish+Vector2(0,3),Color("#fff3d1"))
	draw_string(ThemeDB.fallback_font,start+Vector2(0,13),"32 m",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#fff3d1"))
