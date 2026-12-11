extends RefCounted
## Private owner cache only. No credentials, downloads, save access or packaged script execution.
const MODEL:="anfa_face_review.glb"
const ZIP:="Anfa_P03_Facial_Geometry_Review.zip"
const MODEL_SIZE:=20501572
const MODEL_SHA:="19c2533c6a3578f5e4a63ca588951a5241e54cbb5ab9c8f15125dd27982ab906"
const ZIP_SIZE:=57309436
const ZIP_SHA:="21df102045d8ac7a546fddf3171b1f9999ceb51312331d6c8f6ad2885b6974fa"
const SOURCE:="https://drive.google.com/file/d/18dTn3L5IY8bIa-58QPFyAY8b8NyIkcf-/view"
const CACHE_DIR:="user://private_anfa_assets"
const BUNDLED_DIR:="res://art/p03/owner_payload"
const PART_COUNT:=11
const PART_SIZE:=2000000
static var searched:=false
static var selected:=""
static var status:="not searched"

static func direct_allowed() -> bool:
	var args:=OS.get_cmdline_user_args()
	if "--anfa-baseline" in args or "--anfa-skin-preview" in args or "--anfa-face-preview" in args: return false
	if "--qa-fresh" in args or "--anfa-review-test" in args or DisplayServer.get_name()=="headless":
		return "--qa-fresh" in args and "--anfa-p03-direct-test" in args
	if String(ProjectSettings.get_setting("application/config/name","")).begins_with("WILDHAVEN-ANFA-REVIEW-"): return false
	return true

static func exact_file(path:String,size:int,digest:String) -> bool:
	if not FileAccess.file_exists(path): return false
	var file:=FileAccess.open(path,FileAccess.READ)
	if file==null:return false
	var length:=file.get_length()
	file.close()
	return length==size and FileAccess.get_sha256(path)==digest

static func digest(bytes:PackedByteArray) -> String:
	var ctx:=HashingContext.new()
	if ctx.start(HashingContext.HASH_SHA256)!=OK or ctx.update(bytes)!=OK:return ""
	return ctx.finish().hex_encode()

static func cache_from_zip(path:String,target:String) -> bool:
	if not exact_file(path,ZIP_SIZE,ZIP_SHA):return false
	var zip:=ZIPReader.new()
	if zip.open(path)!=OK:return false
	var matches:=0
	for name_value in zip.get_files():
		if name_value==MODEL:matches+=1
	if matches!=1:
		zip.close()
		return false
	var bytes:=zip.read_file(MODEL)
	zip.close()
	return cache_from_bytes(bytes,target)

static func cache_from_bytes(bytes:PackedByteArray,target:String)->bool:
	if bytes.size()!=MODEL_SIZE or digest(bytes)!=MODEL_SHA:return false
	if DirAccess.make_dir_recursive_absolute(target.get_base_dir())!=OK:return false
	var tmp:=target+".tmp-"+str(OS.get_process_id())+"-"+str(Time.get_ticks_usec())
	var file:=FileAccess.open(tmp,FileAccess.WRITE)
	if file==null:return false
	file.store_buffer(bytes)
	file.flush()
	file.close()
	if not exact_file(tmp,MODEL_SIZE,MODEL_SHA):
		DirAccess.remove_absolute(tmp)
		return false
	# Same directory rename: no partial verified file is exposed to another launch.
	if DirAccess.rename_absolute(tmp,target)!=OK:
		DirAccess.remove_absolute(tmp)
		return exact_file(target,MODEL_SIZE,MODEL_SHA)
	return exact_file(target,MODEL_SIZE,MODEL_SHA)

# The private main checkout contains the exact model bytes, not a second game.
# Splitting is transport only. No network, ZIP download or external script.
static func bundled_bytes()->PackedByteArray:
	var data:=PackedByteArray()
	for index in range(PART_COUNT):
		var path:=BUNDLED_DIR.path_join("anfa-%02d.bin"%index)
		var expected:=PART_SIZE if index<PART_COUNT-1 else MODEL_SIZE-PART_SIZE*(PART_COUNT-1)
		var file:=FileAccess.open(path,FileAccess.READ)
		if file==null:return PackedByteArray()
		if file.get_length()!=expected:
			file.close()
			return PackedByteArray()
		var part:=file.get_buffer(expected)
		file.close()
		if part.size()!=expected:return PackedByteArray()
		data.append_array(part)
	if data.size()!=MODEL_SIZE or digest(data)!=MODEL_SHA:return PackedByteArray()
	return data

static func resolve() -> String:
	if not direct_allowed():return ""
	if searched:return selected
	searched=true
	var target:=ProjectSettings.globalize_path(CACHE_DIR.path_join(MODEL_SHA+".glb"))
	if exact_file(target,MODEL_SIZE,MODEL_SHA):
		selected=target
		status="verified persistent local asset"
		print("ANFA P03: ",status)
		return selected
	var args:=OS.get_cmdline_user_args()
	# Keep explicit ZIP test fixtures isolated from the bundled normal path.
	var zip_test:=false
	for arg in args:
		if arg.begins_with("--anfa-p03-test-zip="):zip_test=true
	if not zip_test and cache_from_bytes(bundled_bytes(),target):
		selected=target
		status="verified Anfa P03 installed from official game files"
		print("ANFA P03: ",status)
		return selected
	var candidates:Array[String]=[]
	if "--anfa-p03-direct-test" in args:
		for arg in args:
			if arg.begins_with("--anfa-p03-test-zip="):candidates.append(arg.trim_prefix("--anfa-p03-test-zip="))
	else:
		var game:=ProjectSettings.globalize_path("res://").simplify_path()
		var repo:=game.path_join("../..").simplify_path()
		var downloads:=OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
		if not downloads.is_empty():candidates.append(downloads.path_join(ZIP))
		candidates.append(repo.path_join(ZIP))
		candidates.append(game.path_join(ZIP))
		candidates.append(repo.path_join("assets/external/01 - Character Assets/Anfa/P03-facial-geometry-review-20261210").path_join(ZIP))
	for path in candidates:
		if cache_from_zip(path,target):
			selected=target
			status="verified and installed persistent local asset"
			print("ANFA P03: ",status," from ",path)
			return selected
	status="bundled model and private P03 ZIP missing or invalid; standard avatar retained"
	print("ANFA P03: ",status,". Source: ",SOURCE)
	return ""
