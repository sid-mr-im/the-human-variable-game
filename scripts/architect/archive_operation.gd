extends RefCounted
## One operation session. Each mutation checks its stage before committing anything.
## Only the ordered first -> engineer -> later -> press edges exist in this proof.

const Book := preload("res://data/plans/archive.gd")
enum Stage { PLAN, ENGINEER, REVISE, PRESS, RESOLVED }
var actions: Array = []
var stage := Stage.PLAN
var reserved := ""
var backup := ""
var authorized_press := ""
var transfer := ""
var decision := ""
var _knowledge := {"mara":{}, "nia":{}}
var _history: Array[Dictionary] = []
var _sent: Array[String] = []
var counsel_decision := ""
var counsel_active := false
var file_checked := false


func history() -> Array[Dictionary]:
	return _history.duplicate(true)


func knows(actor: String, fact: String) -> bool:
	return _knowledge.has(actor) and _knowledge[actor].has(fact)


func _record(id: String, time: String, text: String, causes: Array) -> void:
	_history.append({"id":id, "time":time, "text":text, "causes":causes.duplicate()})


func _deliver(id: String, first: bool, causes: Array) -> void:
	var lead: Dictionary = Book.LEADS[id]
	var event := ("first." if first else "later.") + id
	_record(event, "18:42" if first else "18:49", lead.label, causes)
	for actor: String in lead.to:
		_knowledge[actor][lead.fact] = event
	_sent.append(id)


func validate(first: Array, later: String, alternate := "") -> String:
	if stage != Stage.PLAN:
		return "The first delivery is already committed."
	if first.is_empty() or first.size() > 2:
		return "Choose one or two initial actions."
	var seen := {}
	for id in first:
		if not Book.FIRST.has(id) or seen.has(id):
			return "Choose different initial actions from the list."
		seen[id] = true
	if not Book.LATER.has(later) or first.has(later):
		return "Reserve one new follow-up for Nia."
	if not alternate.is_empty():
		if not Book.LEADS[later].has("requires") or alternate not in ["cut_nia","shelf_nia"] or first.has(alternate):
			return "A backup needs an unused press lead and a conditional first choice."
	return ""


func execute(first: Array, later: String, alternate := "") -> bool:
	if not validate(first,later,alternate).is_empty():
		return false
	for id: String in first:
		_deliver(id,true,[])
	reserved = later
	backup = alternate
	var queued: String = "Queued    /    " + Book.LEADS[later].label
	if not backup.is_empty():
		queued += "    /    Else " + Book.LEADS[backup].label
	_record("queue","18:42",queued,[])
	stage = Stage.ENGINEER
	actions.append(["execute",[first.duplicate(),later,alternate]])
	return true


func actor() -> String:
	match stage:
		Stage.ENGINEER: return "mara"
		Stage.PRESS: return "nia"
		Stage.RESOLVED: return "adrian" if counsel_active else "review"
		_: return "elias"


func mail_for_mara() -> bool:
	return not _knowledge.mara.is_empty()


func mail() -> Array[String]:
	var lines: Array[String] = []
	if actor() in ["mara","nia"]:
		for fact in _knowledge[actor()]:
			lines.append(Book.MAIL[fact])
	return lines


func engineer_choices() -> Array[String]:
	var choices: Array[String] = []
	if stage == Stage.ENGINEER:
		for id: String in Book.ENGINEER:
			var needed: String = Book.ENGINEER[id].get("needs","")
			if needed.is_empty() or knows("mara",needed):
				choices.append(id)
	return choices


func resolve_engineer(id: String) -> bool:
	if not engineer_choices().has(id):
		return false
	var result: Dictionary = Book.ENGINEER[id]
	var causes := []
	if result.has("needs"):
		causes.append(_knowledge.mara[result.needs])
	transfer = id
	_record("mara."+id,"18:46",result.event,causes)
	stage = Stage.REVISE
	actions.append(["resolve_engineer",id])
	return true


func remaining() -> Array[String]:
	var ids: Array[String] = []
	if stage == Stage.REVISE:
		for id: String in Book.LATER:
			if not _sent.has(id):
				ids.append(id)
	return ids


func condition_met(id: String) -> bool:
	return Book.LATER.has(id) and Book.LEADS[id].get("requires",transfer) == transfer


func delivery_for(id: String) -> String:
	if not remaining().has(id):
		return ""
	if condition_met(id):
		return id
	if id == reserved and remaining().has(backup):
		return backup
	return ""


func dispatch(id: String) -> bool:
	if not remaining().has(id):
		return false
	var origin := "queue"
	if id != reserved:
		origin = "revision"
		_record(origin,"18:48","Replaced queue    /    "+Book.LEADS[id].label,["queue","mara."+transfer])
	var causes := [origin,"mara."+transfer]
	var sent := delivery_for(id)
	if not sent.is_empty():
		if sent != id:
			_record("backup","18:49","Condition failed. Used the reserved alternative.",causes)
			causes = ["backup"]
		_deliver(sent,false,causes)
	else:
		_record("lapsed."+id,"18:49","Condition unmet. No follow-up delivered.",causes)
	stage = Stage.PRESS
	actions.append(["dispatch",id])
	return true


func authorize_press(id: String) -> bool:
	if not authorized_press.is_empty() or id=="decline" or not press_choices().has(id):
		return false
	authorized_press = id
	var causes: Array = _press_routes()[id]
	causes.push_front("mara."+transfer)
	_record("booth.access","18:52","Inez cleared Booth 4 for Nia.",causes)
	actions.append(["authorize_press",id])
	return true


func _press_routes() -> Dictionary:
	# Map each valid action to the receipts that actually enable it.
	var routes := {}
	var requires: Dictionary = Book.ROUTES
	if requires.has(transfer):
		var route: Array = requires[transfer]
		for fact in route.slice(1):
			if knows("nia",fact):
				routes[route[0]] = [_knowledge.nia[fact]]
				if transfer == "host":
					routes[route[0]].append(_knowledge.nia.invite)
				break
	routes["decline"] = []
	return routes


func press_choices() -> Array:
	return _press_routes().keys() if stage == Stage.PRESS else []


func resolve_press(id: String) -> bool:
	if not press_choices().has(id) or (not authorized_press.is_empty() and id not in [authorized_press,"decline"]):
		return false
	var causes: Array = _press_routes()[id]
	if not authorized_press.is_empty():
		causes.append("booth.access")
	causes.push_front("mara."+transfer)
	decision = id
	_record("nia."+id,"18:54",Book.PRESS[id].event,causes)
	if id != "decline":
		_knowledge.nia["recording"] = "nia."+id
	if id == "witness":
		_knowledge.mara["recording"] = "nia.witness"
		_knowledge.mara["father"] = "nia.witness"
	stage = Stage.RESOLVED
	actions.append(["resolve_press",id])
	return true


# The former counsel can consult the public transfer board after the press closes.
# His copy of the inquiry file is personal. No press retrieval facts become his.
func start_counsel() -> bool:
	if stage != Stage.RESOLVED or counsel_active or not counsel_decision.is_empty():
		return false
	counsel_active = true
	actions.append(["start_counsel",""])
	return true


func inspect_file() -> bool:
	if not counsel_active or file_checked:
		return false
	file_checked = true
	_record("adrian.file","18:56","Adrian compared the inquiry list with his carbon copy.",[])
	actions.append(["inspect_file",""])
	return true


func inspect_public_notice() -> bool:
	if not counsel_active or knows("adrian","notice"):
		return false
	_knowledge["adrian"] = {"notice":"adrian.notice"}
	_record("adrian.notice","18:56","Adrian checked the public transfer board.",["mara."+transfer])
	actions.append(["inspect_public_notice",""])
	return true


func resolve_counsel(id: String) -> bool:
	if not counsel_active or not knows("adrian","notice") or id not in ["request","retain"]:
		return false
	counsel_decision = id
	counsel_active = false
	var summary := "Adrian requested preservation of the transfer register." if id=="request" else "Adrian kept his inquiry notes private."
	var causes := ["adrian.notice"]
	if file_checked:
		causes.append("adrian.file")
	_record("adrian."+id,"18:57",summary,causes)
	actions.append(["resolve_counsel",id])
	return true


# The legal file contains a carbon copy of the routing order, not the tape.
# Only the preservation request makes the signed register available for comparison.
var route := ""
var release := ""
var editorial := ""
var ending := ""
var survived := false


func prepare_exit(id: String) -> bool:
	if stage != Stage.RESOLVED or counsel_decision.is_empty() or not route.is_empty():
		return false
	if id not in ["lift","cradle"]:
		return false
	route = id
	var text := "Park the service lift one floor below the parapet." if id=="lift" else "Lock the window cradle beneath the parapet."
	_record("exit","23:41",text,[])
	actions.append(["prepare_exit",id])
	return true


func commit_broadcast(id: String) -> bool:
	if route.is_empty() or not release.is_empty() or id not in ["open","escrow"]:
		return false
	release = id
	_record("broadcast","23:42","Open the relay audit to press." if id=="open" else "Deposit the relay audit with counsel.",["exit"])
	# The relay displays the origin of the actual messages on its public status strip.
	var causes := ["broadcast","first."+_sent[0]]
	_record("origin","23:46","Adrian matched the relay signature to Elias Venn.",causes)
	for person: String in ["nia","mara","adrian"]:
		_knowledge[person]["sender"] = "origin"
	if counsel_decision=="request":
		_record("register","23:47","The preserved register authenticates Adrian’s routing order.",["adrian.request"])
		_knowledge.adrian["order"] = "register"
		_knowledge.nia["order"] = "register"
	actions.append(["commit_broadcast",id])
	return true


func publish(id: String) -> bool:
	if release.is_empty() or not editorial.is_empty() or id not in ["publish","protect"]:
		return false
	if id=="publish" and not knows("nia","recording"):
		return false
	editorial = id
	var causes := ["origin","nia."+decision]
	if knows("nia","order"):
		causes.append("register")
	var text := "Nia reported the missing minutes."
	if id=="publish":
		text = "Nia released the dispatch excerpt."
	elif knows("nia","recording"):
		text = "Nia withheld the audio and reported the missing minutes."
	_record("press","23:51",text,causes)
	ending = "inquiry"
	if knows("nia","order"):
		ending = "order"
		if editorial=="publish":
			ending = "proof"
	elif editorial=="publish":
		ending = "voices"
	_record("defeat","23:58","Adrian revoked Venn’s relay authority. The newsroom kept control.",["origin","press"])
	actions.append(["publish",id])
	return true


func reveal() -> bool:
	if ending.is_empty() or survived:
		return false
	survived = true
	_record("survival","00:06","Elias reached the service lift." if route=="lift" else "Elias reached the window cradle.",["exit","defeat"])
	actions.append(["reveal",""])
	return true
