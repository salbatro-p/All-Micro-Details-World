extends Node3D
const Art = preload("res://presentation/art.gd")
const Plant = preload("res://flora/specimen.gd")
# Close to the established protected camp, with narrow low beds and no route obstacles.
const SITES := [Vector2(0.5,3.65),Vector2(1.8,3.65),Vector2(3.1,3.65),Vector2(4.4,3.65)]
var game: Node3D
var specimens: Array[Node3D] = []
var signs: Array[Label3D] = []
var shown: Array[String] = []

func setup(host: Node3D) -> void:
	game=host
	for i: int in range(SITES.size()):
		var pos: Vector2 = SITES[i]
		var at := Vector3(pos.x,game.ground(pos.x,pos.y),pos.y)
		Art.box(self,at+Vector3(0,.055,0),Vector3(1.12,.12,1.05),"#594435")
		for side: float in [-.54,.54]:
			Art.box(self,at+Vector3(side,.08,0),Vector3(.08,.16,1.13),"#997552")
			Art.box(self,at+Vector3(0,.08,side),Vector3(1.13,.16,.08),"#997552")
		for x: float in [-.48,.48]:
			for z: float in [-.48,.48]:
				Art.tube(self,at+Vector3(x,0,z),at+Vector3(x,.22,z),.035,"#725942",0.0)
		var plant := Plant.new()
		plant.position=at+Vector3.UP*.15
		plant.scale=Vector3.ONE*.66
		add_child(plant)
		specimens.append(plant)
		var sign := Label3D.new()
		sign.position=at+Vector3(0,.56,.56)
		sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		sign.font_size=26
		sign.outline_size=6
		sign.pixel_size=.004
		sign.visibility_range_end=4.5
		add_child(sign)
		signs.append(sign)
		shown.append("")
	refresh()

func refresh() -> void:
	var w: Dictionary=game.state.world()
	var rules: RefCounted=game.state.flora
	var d: Dictionary=rules.data(w)
	for i: int in range(SITES.size()):
		var slot:=str(i)
		var stage: int=rules.stage(w,slot)
		var key := "empty"
		if stage>=0:
			var plot: Dictionary=d.plots[slot]
			var species: Dictionary=rules.catalog.definitions[plot.species]
			key="%s:%d"%[plot.species,stage]
			var wet: int=int(d.water[slot])
			signs[i].text="%d · %s\n%s"%[i+1,species.name.en,"RIPE" if stage==4 else ("DRY" if wet==0 else "%d%%"%int(float(plot.progress)/float(plot.target)*100.0))]
			signs[i].modulate=Color("#b8df93") if stage==4 else Color("#efc69a")
			if shown[i]!=key:
				specimens[i].show_species(species,stage)
			specimens[i].visible=true
		else:
			signs[i].text="%d · EMPTY"%(i+1)
			specimens[i].visible=false
		shown[i]=key
