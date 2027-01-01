extends RefCounted
## Journal of accepted world interactions. The same validator reconstructs a save.
const AREAS := {
	"home":["Elias","Apartment overlooking the tower","17:58",1],
	"hall":["Elias","Reception    ·    Staff break room","18:18",1],
	"floor":["Elias","Archive    ·    Public inspection aisle","18:32",1],
	"cart":["Mara","Transfer floor    ·    Last load","18:45",1],
	"return":["Elias","Reception    ·    Van departure","18:46",1],
	"press":["Nia","Press gallery    ·    Listening booth","18:51",1],
	"records":["Nia","Records desk    ·    Redaction file","19:30",2],
	"law":["Adrian","Legal office    ·    Settlement file","20:40",3],
	"studio":["Nia","Broadcast studio    ·    Right of reply","22:50",4],
	"roof":["Nia","Service landing    ·    Tower terrace","23:48",5],
	"end":["Nia","Tower","23:59",5]
}
const CHAPTERS := ["Prologue","The Dispatcher","The Editor","The Advocate","The Architect","Checkmate"]
var area := "home"
var logbook: Array = []
var flags := {}
var receipts := {}
var sites := {}
var notice := ""
var arrival := ""
var line := ""
var next := ""
var order := 0

func _init() -> void:
	_build()

func actor() -> String:
	return AREAS[area][0]

func has(id: String) -> bool:
	return flags.has(id)

func _site(id: String, x: float, z: float, label: String, words: String, need := "", why := "", to := "") -> void:
	sites[id] = {"at":Vector3(x,0,z),"title":label,"words":words,"need":need,"why":why,"to":to}

func allowed(id: String) -> bool:
	if not sites.has(id): return false
	for clause: String in sites[id].need.split(" ",false):
		var valid := false
		for option: String in clause.split("|"):
			if has(option): valid = true
		if not valid: return false
	return true

func commit(id: String) -> bool:
	if not allowed(id): return false
	var spot: Dictionary = sites[id]
	if has(id) and spot.to=="":
		line = spot.words
		return false
	var owner := actor()
	var old := area
	var words: String = spot.words
	if not receipts.has(owner): receipts[owner] = []
	receipts[owner].append([spot.title,words])
	logbook.append(id)
	flags[id] = true
	_effect(id)
	area = spot.to if spot.to!="" else area
	_build()
	line = words
	if old!=area: line = arrival
	return true

func encode() -> String:
	return JSON.stringify({"format":"field-1","events":logbook})

static func restore(raw: String):
	if raw.length()>32768: return null
	var data: Variant = JSON.parse_string(raw)
	if not data is Dictionary or data.get("format")!="field-1" or not data.get("events") is Array or data.events.size()>120: return null
	var replay = load("res://scripts/architect/field.gd").new()
	for event: Variant in data.events:
		if not event is String or not replay.commit(event): return null
	return replay

func _effect(_id: String) -> void:
	pass

func _build() -> void:
	sites.clear()
	arrival = ""
	match area:
		"home":
			arrival = "Elias|That red light across the water goes out tonight. They’re closing the tower. Inez from the press desk is calling."
			_site("keys",-3.6,2.0,"Jo’s keys and photograph","Elias|She put a blue thread through mine so I’d stop taking hers. Her cat still sleeps on that coat.")
			_site("test",-3.6,-0.6,"Run the acceptance test","Acceptance file   ·   E. Venn|Guarantee enabled. Exchange 6. Eastbank 0. Manual intervention removed at my request. I approved the result eight years ago.")
			_site("inquiry",-3.6,-3.3,"Open the inquiry binder","Elias|Celia certified the transcript. Adrian got Tomas a settlement. Nobody asked who made it impossible for him to intervene.")
			_site("officials",3.6,-3.3,"Study the seven-year wall","Elias|Saye signed the guarantee. Ruth relayed his order. Every year I asked for the original. Every year they sent me the same nine-minute hole.")
			_site("closure",3.6,2,"Unfold the closure notice","Tower notice|Last van 18:46. The originals leave for sealed storage. Named press appointments only. Personal addresses are recorded on these calls.")
			_site("phone",0,-4.5,"Answer Inez","Inez Bell   ·   phone|Remember the tower link you installed? The maintenance ledger lists a second recorder. Tonight’s van takes it at 18:46. You can’t hear it. A reporter can.")
			_site("nia",3.6,-0.6,"Open Nia’s investigation and call her","Elias   ·   calling Nia Reyes|Your byline lists this number. The tower may have your father’s objection. It could clear him and put my name on the order. Meet me before the van leaves.","phone","Elias|Nia’s published a new piece on her father. Let me hear what Inez has first.")
			_site("depart",0,5.6,"Leave for the tower","Elias|I can reach the lobby by ferry.","phone nia","Elias|I need a reporter who can request a hearing. Inez knows the restrictions. Nia’s number is on her article.","hall")
		"hall":
			arrival = "Nia Reyes   ·   tower reception|I came because you knew Dad. Get me a time at the press desk. I’ll find out what I can without you."
