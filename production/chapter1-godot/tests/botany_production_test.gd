extends SceneTree
const State=preload("res://state.gd")
const Plant=preload("res://flora/specimen.gd")
var failures: Array[String]=[]
func check(ok: bool,label: String) -> void:
	if not ok: failures.append(label)
func _initialize() -> void:
	var s:=State.new()
	s.start(8063)
	s.world().buildings.camp=true
	s.world().buildings.bench=true
	s.add("fiber",100)
	s.add("water",100)
	s.food=40
	for id: String in s.flora.catalog.definitions:
		var item:=id+"_produce"
		s.add(item,1)
		check(item in s.pack_items(),"pack "+id)
		var fresh: bool=s.flora.catalog.definitions[id].game.edible_in_game
		check(s.flora.can_eat(s,id)==fresh,"eligibility "+id)
		var p:=Plant.new()
		for stage: int in range(5):
			p.show_species(s.flora.catalog.definitions[id],stage)
			check(p.geometry.get_child_count()==1,"mesh node "+id)
			var mesh: Mesh=p.geometry.get_child(0).mesh
			check(mesh.get_surface_count()<=2 and mesh.get_surface_count()>0,"surface budget "+id)
		p.free()
	check(s.flora.plant(s,"0","radish"),"plant")
	s.advance(28)
	var water: int=int(s.world().botany.water["0"])
	s.advance(60)
	check(int(s.world().botany.water["0"])==water,"ripe water")
	check(not s.flora.irrigate(s,"0"),"ripe irrigation")
	check(not s.flora.harvest(s,"0").is_empty(),"harvest")
	var t:=State.new()
	check(t.restore(JSON.parse_string(JSON.stringify(s.snapshot()))),"checkpoint")
	check("radish_produce" in t.pack_items(),"restored pack")
	print("BOTANY_PRODUCTION failures=",failures)
	quit(0 if failures.is_empty() else 1)
