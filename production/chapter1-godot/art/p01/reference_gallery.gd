extends Node3D
const Kit=preload("res://art/p01/reference_kit.gd")
func _ready()->void:
	Kit.lineup(self)
	# Neutral studio under the same original warm/cool palette; no game save.
	for spec:Array in [["Limestone",Vector3(-4,0,1.5)],["Oak trunk and crown",Vector3(-.9,0,1.5)],["Fern",Vector3(3.2,0,1.5)],["Ruin wall",Vector3(-3,0,5.2)],["Field axe",Vector3(.5,0,5.2)],["Folded canvas",Vector3(2.8,0,5.2)]]:
		var label:=Label3D.new()
		label.text=spec[0]
		label.font_size=32
		label.pixel_size=.007
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		add_child(label)
		label.position=spec[1]+Vector3.UP*.15
