extends RefCounted
const OPTIONS := {"field_of_view":60.0,"look_speed":1.0,"volume":0.7,"hud_scale":1.0,"invert_y":false,"reduced_motion":false,"toggle_gather":false,"exploration_hints":true}
const PROFILES := "user://chapter-one/expeditions"
var values: Dictionary = OPTIONS.duplicate()
var active_profile := "legacy"
var path := "user://wildhaven-settings-v1.cfg"

func make_value(key: String, value: Variant) -> Variant:
	if not OPTIONS.has(key):
		return null
	if key in ["invert_y","reduced_motion","toggle_gather","exploration_hints"]:
		return value if value is bool else OPTIONS[key]
	if not (value is int or value is float) or not is_finite(float(value)):
		return OPTIONS[key]
	match key:
		"field_of_view": return clampf(float(value),55.0,90.0)
		"look_speed": return clampf(float(value),0.4,2.0)
		"volume": return clampf(float(value),0.0,1.0)
		"hud_scale": return clampf(float(value),0.8,1.25)
	return OPTIONS[key]

func update(key: String, value: Variant) -> void:
	var reading: Variant = make_value(key,value)
	if reading != null:
		values[key] = reading

func valid_profile(id: String) -> bool:
	return id == "legacy" or (id.begins_with("field-") and id.length() <= 42 and id.substr(6).is_valid_int() and int(id.substr(6)) > 0)

func folder(id: String) -> String:
	return "user://chapter-one" if id == "legacy" or not valid_profile(id) else PROFILES.path_join(id)

func new_id() -> String:
	return "field-%d%d" % [int(Time.get_unix_time_from_system()),Time.get_ticks_msec() % 100000]

func read() -> void:
	var content := ConfigFile.new()
	if content.load(path) != OK:
		return
	for key in OPTIONS:
		update(key,content.get_value("settings",key,OPTIONS[key]))
	var profile: Variant = content.get_value("save","active","legacy")
	if profile is String and valid_profile(profile):
		active_profile = profile

func write() -> bool:
	var content := ConfigFile.new()
	for key in values:
		content.set_value("settings",key,values[key])
	content.set_value("save","active",active_profile)
	return content.save(path) == OK

func profiles() -> Array[String]:
	var all: Array[String] = []
	var data := DirAccess.open(PROFILES)
	if data != null:
		for label in data.get_directories():
			if valid_profile(label):
				all.append(label)
	all.sort()
	all.reverse()
	all.append("legacy")
	return all
