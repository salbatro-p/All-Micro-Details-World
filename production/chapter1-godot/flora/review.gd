extends Node3D
const Ledger = preload("res://flora/ledger.gd")
const Specimen = preload("res://flora/specimen.gd")
var ledger := Ledger.new()
var specimen := Specimen.new()
var species_ids: Array[String] = []
var selector := OptionButton.new()
var status := Label.new()
var conditions := OptionButton.new()
var selected := ""
var earned := 0

func _ready() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#25383c")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#b2c7c1")
	env.environment.ambient_light_energy = 0.85
	add_child(env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-45,-30,0)
	key.light_color = Color("#ffdfb4")
	key.light_energy = 1.4
	key.shadow_enabled = true
	add_child(key)
	var camera := Camera3D.new()
	camera.position = Vector3(3.3,2.5,4.4)
	add_child(camera)
	camera.look_at(Vector3(0,0.85,0))
	camera.current = true
	add_child(specimen)
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position=Vector2(22,22)
	panel.custom_minimum_size=Vector2(310,0)
	layer.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",10)
	panel.add_child(box)
	var heading := Label.new()
	heading.text="WILDHAVEN / BOTANICAL FIELD REVIEW"
	box.add_child(heading)
	box.add_child(selector)
	for id: String in ledger.definitions:
		species_ids.append(id)
		selector.add_item(str(ledger.definitions[id].name.en))
	selector.item_selected.connect(select_species)
	box.add_child(conditions)
	conditions.add_item("Suitable conditions")
	conditions.add_item("Drought")
	conditions.add_item("Deep shade")
	conditions.add_item("Cold snap")
	for entry: Array in [["Plant / reset",reset],["Advance 10 expedition ticks",advance_ten],["Harvest",harvest]]:
		var b := Button.new()
		b.text=entry[0]
		b.pressed.connect(entry[1])
		box.add_child(b)
	status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size=Vector2(295,0)
	box.add_child(status)
	if not species_ids.is_empty():
		select_species(0)

func select_species(i: int) -> void:
	selected=species_ids[i]
	reset()

func reset() -> void:
	ledger.plots.clear()
	ledger.plant("review",selected)
	refresh()

func advance_ten() -> void:
	var p: Dictionary=ledger.profiles[ledger.definitions[selected].game.profile]
	var moisture: float=(float(p.moisture[0])+float(p.moisture[1]))*0.5
	var temperature: float=float(p.optimum_c)
	var light := 1.0
	match conditions.selected:
		1: moisture=0.0
		2: light=0.0
		3: temperature=-15.0
	ledger.advance(10.0,temperature,moisture,light)
	refresh()

func harvest() -> void:
	var receipt: Dictionary=ledger.harvest("review")
	earned+=int(receipt.get("quantity",0))
	refresh()

func refresh() -> void:
	var d: Dictionary=ledger.definitions[selected]
	var stage: int=ledger.stage("review")
	specimen.show_species(d,stage)
	var plot: Dictionary=ledger.plots.get("review",{})
	status.text="%s | %s\n%s\nStage %d / 4 | %.1f / %.1f ticks\nReview harvest units: %d\nReal timing: %s days (%s)" % [d.name.en,d.name.ar,d.taxon,stage,float(plot.get("progress",0)),float(plot.get("target",0)),earned,str(d.real.first_harvest_days),d.real.timing_basis]
