extends SceneTree
const Groups=preload("res://wildlife/ecosystem/group_logic.gd")
const Tracks=preload("res://wildlife/ecosystem/track_pool.gd")
var failed:=0
func check(ok: bool, label: String) -> void:
	if not ok:
		failed+=1
		printerr("FAIL: ",label)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	check(Groups.group_size({"group_min":20})==3,"group cap")
	check(Groups.group_size({"group_min":1})==1,"solitary")
	var peers: Array[Vector3]=[Vector3(.5,0,0)]
	check(Groups.social_offset(Vector3.ZERO,peers).x<0.0,"separation")
	peers=[Vector3(6,0,0)]
	check(Groups.social_offset(Vector3.ZERO,peers).x>0.0,"cohesion")
	var pool:=Tracks.new()
	root.add_child(pool)
	for i in range(100):
		pool.emit_track(Vector3(i,0,0),Vector3.FORWARD,Vector3.UP,1.0)
	check(pool.get_child_count()==48,"fixed allocation")
	check(pool.cursor==4,"ring reuse")
	pool.advance(31.0)
	for item in pool.slots: check(not item.visible,"expired track")
	pool.reset()
	check(pool.cursor==0,"pool reset")
	print("P05 groups and track pool failures: ",failed)
	quit(1 if failed else 0)
