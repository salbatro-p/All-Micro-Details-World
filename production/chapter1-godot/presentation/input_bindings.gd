extends RefCounted
const MOVEMENT := {
	"wild_left":[KEY_A,JOY_AXIS_LEFT_X,-1.0],
	"wild_right":[KEY_D,JOY_AXIS_LEFT_X,1.0],
	"wild_forward":[KEY_W,JOY_AXIS_LEFT_Y,-1.0],
	"wild_back":[KEY_S,JOY_AXIS_LEFT_Y,1.0],
	"wild_look_left":[0,JOY_AXIS_RIGHT_X,-1.0],
	"wild_look_right":[0,JOY_AXIS_RIGHT_X,1.0],
	"wild_look_up":[0,JOY_AXIS_RIGHT_Y,-1.0],
	"wild_look_down":[0,JOY_AXIS_RIGHT_Y,1.0],
}
const PAD_KEYS := {
	JOY_BUTTON_A:KEY_SPACE, JOY_BUTTON_B:KEY_B, JOY_BUTTON_X:KEY_E, JOY_BUTTON_Y:KEY_J,
	JOY_BUTTON_START:KEY_ESCAPE, JOY_BUTTON_DPAD_UP:KEY_F5,
	JOY_BUTTON_DPAD_DOWN:KEY_M, JOY_BUTTON_BACK:KEY_I,
	JOY_BUTTON_LEFT_SHOULDER:KEY_G, JOY_BUTTON_DPAD_LEFT:KEY_X, JOY_BUTTON_DPAD_RIGHT:KEY_C,
}

static func install() -> void:
	for action in MOVEMENT:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action,0.20)
		var entry: Array = MOVEMENT[action]
		if entry[0] != 0:
			var keyboard := InputEventKey.new()
			keyboard.physical_keycode = entry[0]
			InputMap.action_add_event(action,keyboard)
		var gamepad := InputEventJoypadMotion.new()
		gamepad.device = -1
		gamepad.axis = entry[1]
		gamepad.axis_value = entry[2]
		InputMap.action_add_event(action,gamepad)
	if not InputMap.has_action("wild_sprint"):
		InputMap.add_action("wild_sprint")
		var sprint := InputEventKey.new()
		sprint.physical_keycode = KEY_SHIFT
		InputMap.action_add_event("wild_sprint",sprint)
		var stick := InputEventJoypadButton.new()
		stick.device = -1
		stick.button_index = JOY_BUTTON_LEFT_STICK
		InputMap.action_add_event("wild_sprint",stick)
	if not InputMap.has_action("wild_jump"):
		InputMap.add_action("wild_jump")
		var keyboard := InputEventKey.new()
		keyboard.physical_keycode = KEY_SPACE
		InputMap.action_add_event("wild_jump",keyboard)
		var confirm := InputEventJoypadButton.new()
		confirm.device = -1
		confirm.button_index = JOY_BUTTON_A
		InputMap.action_add_event("wild_jump",confirm)
	if not InputMap.has_action("wild_dive"):
		InputMap.add_action("wild_dive")
		var key := InputEventKey.new()
		key.physical_keycode = KEY_CTRL
		InputMap.action_add_event("wild_dive",key)
		var trigger := InputEventJoypadButton.new()
		trigger.device = -1
		trigger.button_index = JOY_BUTTON_RIGHT_SHOULDER
		InputMap.action_add_event("wild_dive",trigger)

	if not InputMap.has_action("wild_gather"):
		InputMap.add_action("wild_gather",0.26)
		var mouse := InputEventMouseButton.new()
		mouse.button_index=MOUSE_BUTTON_LEFT
		InputMap.action_add_event("wild_gather",mouse)
		var trigger := InputEventJoypadMotion.new()
		trigger.device=-1
		trigger.axis=JOY_AXIS_TRIGGER_RIGHT
		trigger.axis_value=1.0
		InputMap.action_add_event("wild_gather",trigger)

static func look_curve(input: Vector2) -> Vector2:
	var amount:=minf(1.0,input.length())
	return input.normalized()*(.38*amount+.62*amount*amount) if amount>.0001 else Vector2.ZERO

static func key_from_pad(button: int) -> int:
	return PAD_KEYS.get(button,0)
