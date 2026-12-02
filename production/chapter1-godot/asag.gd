extends RefCounted
const CATEGORIES := ["Materials","Physics","Chemistry","Mechanics","Electronics","Biology","Agriculture",
	"Architecture","Energy","Manufacturing","Automation","Unknown Science"]
const TABS := ["Overview","Geology / origin","Identification","Properties","Extraction","Processing","Inventions","Discoveries"]
const DEPTHS := ["Quick","Engineering","Scientific"]
const STAGES := ["theoretical","discovered","identified","verified","applied","mastered"]
const SOURCES := {
	"quartz":"ASAG_QUARTZ.md · Mineralogical Magazine quartz review · OSHA silica background",
	"hybrid":"ASAG_HYBRID_APPROVED.md",
	"world":"CHAPTER_I_OVERWORLD.md",
	"ohm":"OpenStax University Physics II §9.4 and §9.5",
}
const QUARTZ := [
	"A crystalline form of silicon dioxide (SiO₂).",
	"Known hosts include granite, hydrothermal veins and some quartz sands; these are general facts, not game coordinates.",
	"Hardness, fracture, luster and other observations help identify a specimen; color alone is not reliable.",
	"Alpha-quartz is trigonal, Mohs hardness 7, density about 2.65 g/cm³. A material property is not a crafting unlock.",
	"Loose specimens are gathered in-game. Respirable crystalline silica dust is hazardous. This game gives no practical mining procedure.",
	"Glass, controlled crystal production and silicon purification are distinct branches.",
	"Silica glass, optical components and later resonators depend on different supporting processes and equipment.",
	"Quartz branches maintain independent evidence. Testing optics does not verify piezoelectricity.",
]

var entries: Dictionary = {}

func _init() -> void:
	var file := FileAccess.open("res://data/asag_catalog.json",FileAccess.READ)
	if file == null:
		push_error("ASAG data missing")
		return
	var raw: Variant = JSON.parse_string(file.get_as_text())
	if not raw is Dictionary or raw.get("schema_version") != 1 or not raw.get("catalog") is Array:
		push_error("Bad ASAG schema")
		return
	for row in raw.catalog:
		if not row is Dictionary or not row.get("id") is String or row.get("category") not in CATEGORIES or entries.has(row.id):
			push_error("Invalid or repeated ASAG entry")
			entries.clear()
			return
		entries[row.id] = row

func reason(state: RefCounted, entry: Dictionary) -> String:
	if entry.id == "gateway":
		return "Requires advanced civilization. The test crossing does not unlock this page."
	if entry.gate == null:
		return ""
	if entry.gate == "kiln" and state.world().buildings.has("kiln"):
		return ""
	if entry.gate == "kiln":
		return "Build the kiln (6)."
	return "Requires %s; that capability is not available in this build." % entry.gate

func find_entries(query: String, only_category: String) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var q := query.strip_edges().to_lower()
	for row in entries.values():
		if (only_category == "All" or only_category == row.category) and (q.is_empty() or q in ("%s %s %s" % [row.id,row.name,row.summary]).to_lower()):
			results.append(row)
	return results

func page(state: RefCounted,id: String, tab: int, depth: int) -> Dictionary:
	if not entries.has(id) or tab < 0 or tab >= TABS.size() or depth < 0 or depth >= DEPTHS.size():
		return {}
	var row: Dictionary = entries[id]
	var locked := reason(state,row)
	var body: String = row.summary
	var extra := ""
	var source := ""
	var stages := {}
	if not locked.is_empty():
		return {"title":row.name,"body":body,"extra":extra,"source":source,"locked":locked,"evidence":stages}
	if id == "MIN_QUARTZ":
		body = QUARTZ[tab]
		stages = {
			"quartz.glass":["theoretical"] + (["discovered"] if state.knowledge.has("quartz_observed") else []) + (["identified","verified","applied"] if state.knowledge.has("optics_tested") else []),
			"quartz.piezo":["theoretical"],
		}
	elif tab == 6:
		body = "Related concepts: %s" % ", ".join(row.links) if not row.links.is_empty() else "No related blueprint in this build."
	elif tab == 7:
		body = "Theoretical entry. No linked field observations yet."
	elif tab not in [0,3,5]:
		body = "No reviewed text for this tab yet."
	if depth > 0:
		extra = row.eng if depth == 1 else row.sci
		source = SOURCES.get(row.ref,SOURCES.hybrid)
	return {"title":row.name,"body":body,"extra":extra,"source":source,"locked":locked,"evidence":stages}

static func ohm(voltage: float,resistance: float) -> Dictionary:
	if not is_finite(voltage) or not is_finite(resistance) or voltage<1.0 or voltage>24.0 or resistance<50.0 or resistance>1000.0:
		return {}
	return {"milliamps":1000.0*voltage/resistance,"watts":voltage*voltage/resistance}

static func composition(mass: float) -> Dictionary:
	if not is_finite(mass) or mass<=0.0 or mass>10000.0:
		return {}
	return {"silicon":mass*0.4674,"oxygen":mass*0.5326}

static func motor(torque_nm: float,omega_rad_s: float,input_w: float) -> Dictionary:
	if not is_finite(torque_nm) or not is_finite(omega_rad_s) or not is_finite(input_w) or torque_nm<0 or omega_rad_s<0 or input_w<=0:
		return {}
	var output := torque_nm*omega_rad_s
	if not is_finite(output) or output > input_w:
		return {}
	return {"output_w":output,"efficiency":output/input_w}
