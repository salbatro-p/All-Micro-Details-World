extends RefCounted
const Ledger=preload("res://basin/water_ledger.gd")
var stem: String="user://wildhaven-tidal-basin-v18"
const MAX_REV := 2000000

func read_slot(slot: int) -> Dictionary:
	var path:="%s-%d.json" % [stem,slot]
	if not FileAccess.file_exists(path):
		return {}
	var parser:=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path))!=OK:
		return {}
	var raw: Variant=parser.data
	if not raw is Dictionary or raw.size()!=2 or not Ledger.number(raw.get("revision"),1,MAX_REV):
		return {}
	var trial:=Ledger.new()
	if not trial.restore(raw.get("world")):
		return {}
	return {"slot":slot,"revision":int(raw.revision),"world":trial.snapshot()}

func latest() -> Dictionary:
	var a:=read_slot(0)
	var b:=read_slot(1)
	return b if int(b.get("revision",0))>int(a.get("revision",0)) else a

func write(book: RefCounted) -> bool:
	var current:=latest()
	var rev:=int(current.get("revision",0))+1
	if rev>MAX_REV:
		return false
	var slot:=1-int(current.get("slot",1))
	var trial:=Ledger.new()
	if not trial.restore(book.snapshot()):
		return false
	var f:=FileAccess.open("%s-%d.json" % [stem,slot],FileAccess.WRITE)
	if f==null:
		return false
	f.store_string(JSON.stringify({"revision":rev,"world":trial.snapshot()}))
	f.close()
	var saved:=read_slot(slot)
	return not saved.is_empty() and saved.revision==rev and saved.world==trial.snapshot()
