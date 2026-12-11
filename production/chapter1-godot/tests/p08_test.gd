extends SceneTree
const Data=preload("res://construction/build_ledger.gd")
const Net=preload("res://construction/p08_network.gd")
const Geo=preload("res://construction/p08_geometry.gd")
const Builder=preload("res://construction/field_builder.gd")
const State=preload("res://state.gd")
var errors:Array[String]=[]
var checks:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:errors.append(label)
func _initialize()->void:call_deferred("run")
func place(s:RefCounted,kind:String,x:int,z:int,y:int,rot:int=0,support:String="")->String:
	var id:=Data.key(x,z,y)
	check(Data.attach_record(s,Data.entry(kind,x,z,y,rot,support)),"place "+kind+" "+id)
	return id
func run()->void:
	var s:=State.new()
	s.start(54321)
	s.world().buildings={"bench":true,"kiln":true}
	for item:String in ["wood","stone","fiber","ceramic","glass","clay","berries","water"]:s.add(item,1000)
	check(Data.PIECES.size()==28,"28 catalog pieces")
	for kind:String in Data.PIECES:
		if Data.FAMILY.has(kind):check(not Geo.parts(kind).is_empty(),"geometry "+kind)
	check(not Data.attach_record(s,Data.entry("drive",100,100,8,0)),"scientific gate")
	s.knowledge.optics_tested=true
	# 8×8 modular foundation facility, 6 stations, upper level and doorway.
	# Ledger fixture coordinates are not a terrain placement certification.
	for z:int in range(100,108):
		for x:int in range(100,108):place(s,"foundation",x,z,8)
	var station:Dictionary={}
	for row:Array in [["chest",100,100],["drive",101,100],["tank",102,100],["pump",103,100],["grow",104,100],["processor",102,101]]:
		station[row[0]]=place(s,row[0],row[1],row[2],9,0,Data.key(row[1],row[2],8))
	var door:=place(s,"door",100,104,9,0,Data.key(100,104,8))
	var column:=place(s,"stone_column",101,104,9,0,Data.key(101,104,8))
	var upper:=place(s,"ceramic_floor",101,104,17,0,column)
	var stair:=place(s,"stairs",102,104,9,0,Data.key(102,104,8))
	var landing:=place(s,"floor",102,104,13,0,stair)
	place(s,"window",103,104,9,0,Data.key(103,104,8))
	place(s,"stone_panel",104,104,9,0,Data.key(104,104,8))
	place(s,"fence",105,104,9,0,Data.key(105,104,8))
	check(Data.existing(s).size()==78,"large facility record count")
	check(Data.valid(Data.existing(s)),"support and interference save validator")
	var wood_before:=s.count("wood")
	check(not Data.attach_record(s,Data.entry("chest",100,100,9,0)) and s.count("wood")==wood_before,"duplicate no spend")
	check(not Data.recycle(s,column),"cannot remove loaded column")
	check(not Data.recycle(s,Data.key(100,100,8)),"cannot remove loaded foundation")
	check(Net.link(s,station.drive,station.pump,"power"),"drive to pump")
	check(Net.link(s,station.drive,station.processor,"power"),"drive to processor")
	check(Net.link(s,station.tank,station.pump,"water"),"tank to pump")
	check(Net.link(s,station.pump,station.grow,"water"),"pump to grow")
	check(not Net.link(s,station.tank,station.processor,"water"),"incompatible port rejected")
	check(not Net.link(s,station.drive,station.drive,"power"),"self link rejected")
	check(Net.deposit(s,station.drive,"wood",20),"fuel debit")
	check(Net.deposit(s,station.tank,"water",20),"water debit")
	check(Net.deposit(s,station.grow,"berries",12),"seed debit")
	check(Net.deposit(s,station.processor,"clay",10),"clay debit")
	check(not Net.deposit(s,station.drive,"power",1),"no bag power")
	check(not Net.deposit(s,station.tank,"water",-1),"negative rejected")
	check(not Data.recycle(s,station.drive),"stock/link prevents dismantling")
	var before:=s.snapshot()
	var step:=State.new()
	check(step.restore(JSON.parse_string(JSON.stringify(before))),"restore full network from JSON")
	var t:=Time.get_ticks_usec()
	s.advance(200)
	var elapsed:=Time.get_ticks_usec()-t
	for i:int in range(200):step.advance(1)
	check(s.snapshot()==step.snapshot(),"batch equals individual earned ticks")
	var network:=Net.read(s)
	check(network.stations[station.drive].cycles>0,"drive produced")
	check(network.stations[station.pump].cycles>0,"pump operated")
	check(network.stations[station.grow].cycles>0,"crop grown")
	check(network.stations[station.processor].cycles>0,"processor operated")
	var berry_stock:int=int(network.stations[station.grow].output.get("berries",0))
	var bag_before:=s.count("berries")
	check(berry_stock>0 and Net.withdraw(s,station.grow,"berries",berry_stock),"withdraw crop output")
	check(s.count("berries")==bag_before+berry_stock and not Net.withdraw(s,station.grow,"berries",101),"withdraw bounded no duplication")
	check(Net.service(s,station.drive),"paid station service")
	Net.record(s).doors[door]=true
	var restored:=State.new()
	check(restored.restore(JSON.parse_string(JSON.stringify(s.snapshot()))),"save resume facility")
	check(Net.read(restored).doors[door]==true,"door state persisted")
	var corrupt:=s.snapshot()
	corrupt.worlds.overworld.p08.stations[station.drive].input["wood"]=-1
	check(not restored.restore(corrupt),"negative stock save rejected")
	var old:=State.new()
	old.start(54321)
	check(restored.restore(old.snapshot()),"legacy save without P08")
	# Real native collision bodies using the same production spawn implementation.
	var builder:=Builder.new()
	root.add_child(builder)
	var closed:Dictionary=Data.entry("door",0,0,4,0)
	# Geometry is checked directly here; world/placement test stays separate.
	check(Geo.parts("door",false).size()==4 and Geo.parts("door",true)[3][0]!=Geo.parts("door",false)[3][0],"door panel positions")
	var stair_parts:=Geo.parts("stairs")
	check(stair_parts.size()==8 and is_equal_approx(float(stair_parts[7][1].y),1.0),"stair treads")
	builder.queue_free()
	var report:Dictionary={"checks":checks,"failures":errors,"facility_modules":Data.existing(s).size(),"station_count":network.stations.size(),"links":network.links.size(),"batch_200_tick_us":elapsed,"scope":"ledger/geometry and resource conservation; not full playthrough or rendered collision verification"}
	var f:=FileAccess.open("res://qa-reports/p08.json",FileAccess.WRITE)
	if f!=null:f.store_string(JSON.stringify(report,"\t"))
	print("P08_SUMMARY ",JSON.stringify(report))
	quit(0 if errors.is_empty() and f!=null else 1)
