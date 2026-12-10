extends RefCounted
## Read-only index. Reference data never grants items or unlocks a recipe.
const PATH:="res://discovery/catalog.json"
var entries:Array[Dictionary]=[]
var by_id:Dictionary={}
var eras:Dictionary={}
var volumes:Dictionary={}

func _init()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not raw is Dictionary:return
	for item:Variant in raw.get("entries",[]):
		if not item is Dictionary:continue
		var id:String=str(item.get("id",""))
		if id.is_empty() or by_id.has(id):continue
		entries.append(item)
		by_id[id]=item
		eras[int(item.era)]=str(item.era_label)
		volumes[int(item.part)]=int(volumes.get(int(item.part),0))+1

func owned(entry:Dictionary,state:RefCounted)->int:
	var link:Dictionary=entry.get("link",{})
	if link.is_empty():return 0
	var id:String=str(link.id)
	match str(link.kind):
		"stock","related_stock":return state.count(id)
		"building","related_building":return 1 if state.world().buildings.has(id) else 0
	return 0

func acquired(entry:Dictionary,state:RefCounted)->bool:
	if str(entry.status)!="runtime_link":return false
	var link:Dictionary=entry.get("link",{})
	match str(link.get("kind","")):
		"stock":return state.has_acquired(str(link.id))
		"building":return state.has_built_recipe(str(link.id))
	return false

func matching(query:String,era:int,filter:String,state:RefCounted,volume:int=-1)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	var q:=query.strip_edges().to_lower()
	for item:Dictionary in entries:
		if era>=0 and int(item.era)!=era:continue
		if volume>=0 and int(item.part)!=volume:continue
		var link:Dictionary=item.get("link",{})
		match filter:
			"natural":
				if not str(item.kind).contains("طبيعي"):continue
			"invention":
				if not str(item.kind).contains("اختراع"):continue
			"linked":
				if link.is_empty():continue
			"owned":
				if item.status!="runtime_link" or owned(item,state)<=0:continue
			"acquired":
				if not acquired(item,state):continue
			"pending":
				if item.status=="runtime_link":continue
		var searchable:="%s %s %s %s %s %s"%[item.id,item.title,item.kind,item.era_label,link.get("label",""),link.get("id","")]
		if by_id.has(q.to_upper()):
			if str(item.id).to_lower()!=q:continue
		elif not q.is_empty() and not searchable.to_lower().contains(q):continue
		result.append(item)
	result.sort_custom(func(a:Dictionary,b:Dictionary)->bool:
		if int(a.era)!=int(b.era):return int(a.era)<int(b.era)
		if str(a.title)!=str(b.title):return str(a.title)<str(b.title)
		return str(a.id)<str(b.id))
	return result

func status(entry:Dictionary,state:RefCounted)->String:
	var link:Dictionary=entry.get("link",{})
	if link.is_empty():return "REFERENCE · Not implemented"
	if entry.status=="related_runtime":return "RELATED · Exact entry pending"
	if owned(entry,state)>0:return "OWNED · %d"%owned(entry,state)
	if acquired(entry,state):return "ACQUIRED · Not currently held"
	return "AVAILABLE · Not yet acquired"
