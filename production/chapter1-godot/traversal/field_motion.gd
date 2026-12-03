extends "res://frontier/open_coast.gd"
const Contact=preload("res://traversal/contact_motion.gd")
const Washhouse=preload("res://traversal/washhouse.gd")
const TT_CAP:="WILDHAVEN - Chapter I: Field Motion v23"
var contact:=Contact.new()
var old_washhouse: Node3D
var shell: CollisionShape3D
var shoulder:=1.0
var pad_deadzone:=.14
var jump_edge:=false
var motion_note: Label
var shoulder_actual:=.58
var recenter_timer:=0.0

func _ready() -> void:
	super._ready()
	get_window().title=TT_CAP
	saves.stem="user://wildhaven-field-motion-v23"
	resume_button.disabled=saves.latest().is_empty()
	for node in player.get_children():
		if node is CollisionShape3D:
			shell=node
			break
	var page: Control=main_label.get_parent().get_parent().get_parent()
	var card:=panel(page,Vector4(0,1,0,1),Vector4(25,-62,432,-22))
	motion_note=tag(card,"",14,Color("#edddae"))
	card.hide()
	controls.text="Move  WASD   /   Crouch  C or B   /   Jump or climb  Space or A   /   Esc"

func show_title() -> void:
	super.show_title()
	menu_title.text="Field Motion"
	subline.text="Try a tighter camera and two new ways through the old washhouse."
func make_world() -> void:
	super.make_world()
	old_washhouse=Washhouse.new()
	world.add_child(old_washhouse)

func camera_deadzone() -> float:
	return pad_deadzone

func preference_path() -> String:
	return "user://wildhaven-field-motion-v23-settings.cfg"

func settings_extra() -> void:
	slider("Look stick dead zone",.06,.32,pad_deadzone,.01,func(v: float): pad_deadzone=v)

func save_extra(prefs: ConfigFile) -> void:
	prefs.set_value("controls","look_deadzone",pad_deadzone)

func load_extra(prefs: ConfigFile) -> void:
	var raw:=float(prefs.get_value("controls","look_deadzone",.14))
	pad_deadzone=clampf(raw,.06,.32) if is_finite(raw) else .14

func enter_coast(pos: Vector3) -> void:
	super.enter_coast(pos)
	if is_instance_valid(shell):
		contact.reset(shell)
		jump_edge=false
		recenter_timer=0.0
		yaw.position.y=1.5
		shoulder_actual=.58*shoulder
		pitch.position.x=shoulder_actual

func pause_menu() -> void:
	jump_edge=false
	recenter_timer=0.0
	super.pause_menu()

func handle(key: int) -> void:
	if phase!=Phase.PLAY:
		return
	match key:
		KEY_C,KEY_B:
			if contact.path.is_empty():
				contact.wanted=not contact.wanted
		KEY_Q,KEY_X:
			shoulder=-shoulder
		KEY_R:
			recenter_timer=.32
		KEY_SPACE:
			jump_edge=true
		_:
			super.handle(key)

func _unhandled_input(event: InputEvent) -> void:
	if phase==Phase.PLAY:
		if event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_RIGHT_STICK:
			pad=true
			handle(KEY_R)
			return
		if event is InputEventMouseMotion and event.relative.length_squared()>1.0:
			recenter_timer=0.0
		if event is InputEventJoypadMotion and event.axis>=JOY_AXIS_RIGHT_X and event.axis<=JOY_AXIS_RIGHT_Y and absf(event.axis_value)>pad_deadzone:
			recenter_timer=0.0
	super._unhandled_input(event)

func drive_player(direction: Vector2,sprint: bool,held: bool,dt: float,pace: float,push: Vector2) -> void:
	if not is_instance_valid(shell):
		super.drive_player(direction,sprint,held,dt,pace,push)
		return
	contact.shift_pose(player,shell)
	if contact.ducked:
		yaw.position.y=minf(yaw.position.y,.82)
	if jump_edge:
		jump_edge=false
		var f:=Vector3(direction.x,0,direction.y)
		if f.length_squared()<.055:
			f=-yaw.global_basis.z
		if not contact.ducked and pace>.78 and contact.begin(player,f):
			avatar.rotation.y=atan2(-f.x,-f.z)
			move.reset()
		elif not contact.ducked and contact.path.is_empty():
			move.request_jump()
	if contact.step(player,dt):
		return
	var duck_pace:=.51 if contact.ducked else 1.0
	super.drive_player(direction,sprint and not contact.ducked,held and not contact.ducked,dt,pace*duck_pace,push)

func pose_player(dt: float,v: Vector3) -> void:
	if contact.ducked:
		var effort:=clampf(Vector2(v.x,v.z).length()/2.1,0.0,1.0)
		avatar.animate(dt,effort*.44,player.is_on_floor(),true)
		avatar.torso.position.y=.449+sin(avatar.stride*2.0)*effort*.018
		avatar.torso.rotation.x=-.84
		for i in range(2):
			avatar.legs[i].position.y=.448
			avatar.feet.solve(avatar,avatar.legs[i],avatar.knees[i],avatar.boots[i],i,avatar.stride,effort*.43,player.is_on_floor())
		return
	if not contact.path.is_empty():
		avatar.animate(dt,.17,false,true)
		avatar.torso.rotation.x=-.41
		avatar.arms[0].rotation.x=1.64
		avatar.arms[1].rotation.x=1.49
		return
	super.pose_player(dt,v)

func _physics_process(dt: float) -> void:
	if phase==Phase.PLAY and not lock and not paused:
		update_contact_camera(dt)
	super._physics_process(dt)
	if phase==Phase.PLAY and is_instance_valid(motion_note):
		update_motion_note()

func update_contact_camera(dt: float) -> void:
	if recenter_timer>0.0:
		recenter_timer=maxf(0.0,recenter_timer-dt)
		yaw.rotation.y=lerp_angle(yaw.rotation.y,avatar.rotation.y,1.0-exp(-15.5*dt))
		pitch.rotation.x=lerpf(pitch.rotation.x,-.20,1.0-exp(-12.0*dt))
	yaw.position.y=lerpf(yaw.position.y,.80 if contact.ducked else 1.50,1.0-exp(-12.0*dt))
	var side:=.58*shoulder
	var request:=side*.67 if contact.ducked else side
	var offset:=yaw.global_basis.x*request
	var fraction:=contact.shoulder_limit(player,yaw.global_position,offset)
	var safest:=request*fraction
	if signf(safest)==signf(shoulder_actual) and absf(safest)<absf(shoulder_actual):
		shoulder_actual=safest
	else:
		# Side swaps are swept from center, retracting promptly against the old side.
		var current:=yaw.global_basis.x*shoulder_actual
		var current_safe:=contact.shoulder_limit(player,yaw.global_position,current)
		shoulder_actual*=current_safe
		shoulder_actual=lerpf(shoulder_actual,safest,1.0-exp(-13.0*dt))
	pitch.position.x=shoulder_actual
	if contact.ducked:
		boom.spring_length=minf(boom.spring_length,2.9)

func update_motion_note() -> void:
	var note: String=""
	var p:=player.position
	if contact.blocked_stand:
		note="Still under the roof. Walk out to stand."
	elif not contact.path.is_empty():
		note="Climbing the sill"
	elif contact.ducked:
		note="Crouched   /   %s to stand" % ("B" if pad else "C")
	elif p.z>22.6 and p.z<25.0 and absf(p.x-Washhouse.LOW_X)<1.2:
		note="Low passage   /   %s to crouch" % ("B" if pad else "C")
	elif p.z>22.6 and p.z<24.5 and absf(p.x-Washhouse.RISE_X)<1.1:
		note="Raised sill   /   %s to climb from the edge" % ("A" if pad else "Space")
	elif show_hints:
		note="Shoulder: %s    /    Center camera: %s" % ["D-pad left" if pad else "Q","R3" if pad else "R"]
	motion_note.text=note
	motion_note.get_parent().visible=note!=""
