extends Control
## Native, resolution-independent reticle. State only follows the real contextual prompt.
const Look = preload("res://presentation/palette.gd")
var targeted := false
var harvest_hit := false
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(32,32)
	resized.connect(queue_redraw)

func set_target(value: bool) -> void:
	if value != targeted:
		targeted = value
		queue_redraw()

func set_harvest_hit(value: bool) -> void:
	if harvest_hit != value:
		harvest_hit = value
		queue_redraw()

func _draw() -> void:
	var center := size * .5
	var tone := Look.WARM if harvest_hit else (Look.MINT if targeted else Color("#e5eee4"))
	var shadow := Color(0.02,0.04,0.05,.85)
	var gap := 6.0 if targeted else 4.0
	var reach := 12.0 if targeted else 8.0
	for direction: Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		draw_line(center+direction*gap,center+direction*reach,shadow,3.5,true)
		draw_line(center+direction*gap,center+direction*reach,tone,1.5,true)
	draw_circle(center,2.2,shadow)
	draw_circle(center,1.3,tone)
	if targeted:
		draw_arc(center,14.,.15,1.42,16,tone,1.3,true)
		draw_arc(center,14.,PI+.15,PI+1.42,16,tone,1.3,true)
