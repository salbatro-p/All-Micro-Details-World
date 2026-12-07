extends RefCounted
## QA-only signal boundary trace, bounded memory; no I/O or console output during frame callbacks.
## Callback wall intervals include scheduling/driver stalls, not exclusive GPU or CPU execution.
const LIMIT:=240
var previous_process:=0
var previous_pre:=0
var previous_post:=0
var process_at:=0
var events: Array[Dictionary]=[]
var overflow:=0
var pre_count:=0
var post_count:=0

func start() -> void:
	RenderingServer.frame_pre_draw.connect(on_pre)
	RenderingServer.frame_post_draw.connect(on_post)

func stop() -> void:
	if RenderingServer.frame_pre_draw.is_connected(on_pre):
		RenderingServer.frame_pre_draw.disconnect(on_pre)
	if RenderingServer.frame_post_draw.is_connected(on_post):
		RenderingServer.frame_post_draw.disconnect(on_post)

func reset() -> void:
	events.clear()
	overflow=0
	previous_process=0
	previous_pre=0
	previous_post=0
	process_at=0
	pre_count=0
	post_count=0

func record(kind: String,now: int,elapsed: int) -> void:
	if elapsed<33333:
		return
	if events.size()>=LIMIT:
		overflow+=1
		return
	events.append({"kind":kind,"at_us":now,"elapsed_us":elapsed})

func on_process(now: int) -> void:
	if previous_process>0:
		record("process_to_process",now,now-previous_process)
	if previous_post>0:
		record("post_to_process",now,now-previous_post)
	previous_process=now
	process_at=now

func on_pre() -> void:
	var now:=Time.get_ticks_usec()
	pre_count+=1
	if process_at>0:
		record("process_to_pre_draw",now,now-process_at)
	previous_pre=now

func on_post() -> void:
	var now:=Time.get_ticks_usec()
	post_count+=1
	if previous_pre>0:
		record("pre_to_post_draw",now,now-previous_pre)
	if previous_post>0:
		record("post_to_post",now,now-previous_post)
	previous_post=now

func snapshot() -> Dictionary:
	return {"events":events.duplicate(true),"overflow":overflow,"pre_draw_count":pre_count,"post_draw_count":post_count,"threshold_us":33333}
