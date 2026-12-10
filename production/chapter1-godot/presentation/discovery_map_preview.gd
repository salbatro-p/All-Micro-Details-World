extends Control
## Local survey preview from the same seeded height function as the world.
const N:=49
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
				col=col.lightened(clampf((dx-dz)*.045,-.25,.25))
				if absf(fposmod(y,10.0))<.8 and y>10.0:col=col.darkened(.16)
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
			draw_circle(pin,10,Color("#c9974e"),false,2.0,true)
			draw_circle(pin,3,Color("#f3d297"))
		else:
			var pin:=p+delta.normalized()*minf(size.x,size.y)*.43
			draw_circle(pin,5,Color("#c9974e"))
	draw_string(ThemeDB.fallback_font,Vector2(size.x-20,19),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#fff3d1"))
	draw_string(ThemeDB.fallback_font,Vector2(8,size.y-8),"128 m survey",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#fff3d1"))
