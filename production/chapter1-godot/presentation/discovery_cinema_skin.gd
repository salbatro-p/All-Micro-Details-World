extends RefCounted
const FRAME=preload("res://presentation/discovery_art/atlas_frame.svg")
const ACTIVE=preload("res://presentation/discovery_art/atlas_active.svg")
const BACKDROP=preload("res://presentation/discovery_art/alpine_engraving.svg")
static func frame(active:bool=false,pad:int=8)->StyleBoxTexture:
	var box:=StyleBoxTexture.new()
	box.texture=ACTIVE if active else FRAME
	for side:int in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		box.set_texture_margin(side,16)
		box.set_content_margin(side,pad)
	return box
static func decorate(button:Button,active:bool=false)->void:
	button.add_theme_stylebox_override("normal",frame(active,6))
	button.add_theme_stylebox_override("hover",frame(true,6))
	button.add_theme_stylebox_override("pressed",frame(true,6))
