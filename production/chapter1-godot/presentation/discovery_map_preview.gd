extends Control
## Local survey preview from the same seeded height function as the world.
const N:=65
const RANGE:=64.0
var terrain:Texture2D
var center:=Vector2.ZERO
var target:Variant=null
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
			var col:=Color("#254e60")
			if y>.15:
				col=Color("#9b9b71").lerp(Color("#527254"),smoothstep(.3,5.0,y))
				col=col.lerp(Color("#a4a39a"),smoothstep(20.0,160.0,y))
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
	var rect:=Rect2(Vector2.ZERO,size)
	draw_rect(rect,Color("#101c20"))
	if terrain!=null:draw_texture_rect(terrain,rect,false)
	for i:int in range(1,4):
		draw_line(Vector2(size.x*i/4.0,0),Vector2(size.x*i/4.0,size.y),Color(1,1,1,.09))
		draw_line(Vector2(0,size.y*i/4.0),Vector2(size.x,size.y*i/4.0),Color(1,1,1,.09))
	draw_rect(rect,Color("#a78b58"),false,1.0)
	var p:=size*.5
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-8),p+Vector2(6,6),p+Vector2(0,3),p+Vector2(-6,6)]),Color("#9deed6"))
	if target is Vector2:
		var delta:Vector2=(target-center)/RANGE
		if absf(delta.x)<=1.0 and absf(delta.y)<=1.0:
			var pin:=p+delta*size*.5
			draw_line(p,pin,Color(.93,.76,.45,.66),1.0,true)
			draw_circle(pin,15,Color(.93,.65,.27,.16))
			draw_circle(pin,10,Color("#c9974e"),false,2.0,true)
			draw_circle(pin,3,Color("#f3d297"))
		else:
			var pin:=p+delta.normalized()*minf(size.x,size.y)*.43
			draw_circle(pin,5,Color("#c9974e"))
	draw_string(ThemeDB.fallback_font,Vector2(size.x-20,19),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#fff3d1"))
	var start:=Vector2(9,size.y-21)
	var finish:=start+Vector2(size.x*.25,0)
	draw_line(start,finish,Color("#fff3d1"),2.0)
	draw_line(start-Vector2(0,3),start+Vector2(0,3),Color("#fff3d1"))
	draw_line(finish-Vector2(0,3),finish+Vector2(0,3),Color("#fff3d1"))
	draw_string(ThemeDB.fallback_font,start+Vector2(0,13),"32 m",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#fff3d1"))
