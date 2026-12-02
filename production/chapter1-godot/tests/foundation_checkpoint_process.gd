extends SceneTree
const Checkpoint = preload("res://checkpoint.gd")
const State = preload("res://state.gd")
const Rules = preload("res://settlement/works_ledger.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=2 or args[0] not in ["write","read"] or not args[1].begins_with("qa-foundation-v12-") or "/" in args[1] or "\\" in args[1]:
		quit(2)
		return
	var path: String=args[1]
	var store:=Checkpoint.new()
	store.folder="user://"+path
	var state:=State.new()
	state.start(54321)
	if args[0]=="write":
		var proof:=Rules.record(state)
		proof.built={"rotor":true,"pump":true,"bed":true}
		proof.enabled=true
		proof.flow=9
		proof.harvests=1
		proof.filed=true
		state.world().buildings.beacon=true
		state.add("water",3)
		var first:=store.save_data(state)
		state.add("water",2)
		var second:=store.save_data(state)
		var test_file:=FileAccess.open(store.folder.path_join("slot1.json"),FileAccess.WRITE)
		if test_file==null:
			quit(3)
			return
		test_file.store_string("{\"hash\":\"simulated interrupted new slot\",\"payload\":\"expired\"}")
		test_file.close()
		print("FOUNDATION CHECKPOINT writer old=",first," new=",second," pid=",OS.get_process_id())
		quit(0 if first and second else 1)
		return
	var ok:=store.load_data(state)
	var e:=Rules.read(state)
	var correct: bool=ok and store.revision==1 and state.count("water")==3 and e.get("filed",false) and e.get("flow",0)==9
	print("FOUNDATION CHECKPOINT reader recovered=",correct," revision=",store.revision," pid=",OS.get_process_id())
	quit(0 if correct else 1)
