extends Control
## A camera-relative compass, not a minimap or terrain route.
const Look = preload("res://presentation/palette.gd")
const NAMES := ["N","NW","W","SW","S","SE","E","NE"]
var heading := 0.0
var target_angle := 0.0
var target_distance := -1.0
var target_active := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(216,40)
	clip_contents = true
	resized.connect(queue_redraw)

static func marker_x(relative: float, width: float) -> float:
	return width*.5-clampf(relative/deg_to_rad(75.),-1.,1.)*maxf(0.,width*.5-10.)

func update_reading(facing: float, relative: float, distance: float) -> void:
	var changed := absf(wrapf(facing-heading,-PI,PI))>.002 or absf(relative-target_angle)>.002 or absf(distance-target_distance)>.1 or (distance>=0.)!=target_active
	if not changed:
		return
	heading = facing
	target_angle = relative
	target_distance = distance
	target_active = distance>=0.
	queue_redraw()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	var half := size.x*.5
	draw_line(Vector2(8,30),Vector2(size.x-8,30),Color("#344b51"),1.)
	for i in range(24):
		var angle := float(i)*TAU/24.
		var relative := wrapf(angle-heading,-PI,PI)
		if absf(relative)>deg_to_rad(75.):
			continue
		var x := marker_x(relative,size.x)
		var major := i%3==0
		draw_line(Vector2(x,30),Vector2(x,21 if major else 26),Look.PAPER if major else Look.MUTED,1.5 if major else 1.)
		if major:
			var direction: String = NAMES[floori(float(i)/3.)]
			draw_string(font,Vector2(x-18,16),direction,HORIZONTAL_ALIGNMENT_CENTER,36,12,Look.PAPER)
	draw_colored_polygon(PackedVector2Array([Vector2(half-4,32),Vector2(half+4,32),Vector2(half,27)]),Look.MINT)
	if target_active:
		var x := marker_x(target_angle,size.x)
		draw_colored_polygon(PackedVector2Array([Vector2(x,19),Vector2(x+5,24),Vector2(x,29),Vector2(x-5,24)]),Look.WARM)
		if absf(target_angle)>deg_to_rad(75.):
			var sign_x := -1. if target_angle>0. else 1.
			draw_line(Vector2(x-sign_x*4,6),Vector2(x+sign_x*3,10),Look.WARM,2.)
			draw_line(Vector2(x+sign_x*3,10),Vector2(x-sign_x*4,14),Look.WARM,2.)
