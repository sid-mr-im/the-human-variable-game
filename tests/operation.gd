extends RefCounted
## Independent expectations for the authored proof. No engine nodes or input needed.

const Session := preload("res://scripts/architect/archive_operation.gd")
const Save := preload("res://scripts/architect/checkpoint.gd")
const Book := Session.Book
var plans := 0
var branches := 0
var routes := {}
var check: Callable


func run(assertion: Callable) -> void:
	check = assertion
	_checkpoints()
	_invalid()
	_recovery()
	_backup()
	_finales()
	# The order of two simultaneous deliveries changes log order only.
	for i in Book.FIRST.size():
		var first := [Book.FIRST[i]]
		_plan(first)
		for j in range(i+1,Book.FIRST.size()):
			_plan(first + [Book.FIRST[j]])
	check.call(plans == 50,"all legal initial plans counted")
	check.call(routes.size() == 5,"four different successful routes plus refusal")
	print("Operation    ",plans," valid plans    ",branches," follow-up combinations    ",routes)


func _invalid() -> void:
	var s := Session.new()
	for first in [[],["unknown"],["receipt"],["booth","booth"],["cut_mara","shelf_mara","booth"]]:
		check.call(not s.execute(first,"case"),"reject invalid delivery")
	check.call(not s.execute(["shelf_nia"],"shelf_nia"),"reject duplicate future lead")
	check.call(not s.execute(["cut_mara"],"booth"),"no reverse dependencies")
	check.call(not s.dispatch("case") and not s.resolve_engineer("hold"),"no out-of-order commit")
	check.call(not s.resolve_press("decline") and s.history().is_empty(),"invalid plans leave no effects")
	s.execute(["shelf_mara"],"case")
	check.call(not s.resolve_engineer("file"),"Mara has no altered index")
	check.call(not s.knows("nia","shelf"),"Mara’s reference is private")
	s.resolve_engineer("seal")
	check.call(not s.dispatch("booth"),"cannot add a meeting after Mara leaves")
	s.dispatch("case")
	check.call(s.mail().is_empty() and s.history().back().id == "lapsed.case","failed condition cannot send")
	check.call(not s.resolve_press("claim") and s.press_choices() == ["decline"],"no slip, no access")
	s.resolve_press("decline")
	check.call(not s.knows("nia","recording"),"a failure does not grant access")


func _recovery() -> void:
	var s := Session.new()
	s.execute(["cut_nia"],"receipt")
	check.call(s.mail().is_empty() and s.engineer_choices() == ["hold","leave"],"Mara sees no private lead")
	s.resolve_engineer("hold")
	var original := s.history()
	var copy := s.history()
	copy[0].text = "tampered"
	check.call(original == s.history(),"history exposed by value")
	s.dispatch("shelf_nia")
	check.call(s.history().slice(0,original.size()) == original and s.history()[3].id == "revision","revision is additive")
	check.call(s.resolve_press("desk") and s.knows("nia","recording"),"a recount can rescue the plan")
	check.call(not s.knows("mara","recording") and not s.knows("elias","recording"),"private playback")


func _plan(first: Array) -> void:
	for pending: String in Book.LATER:
		if first.has(pending):
			continue
		plans += 1
		var s := Session.new()
		check.call(s.execute(first,pending),"valid delivery")
		check.call(not s.execute(first,pending),"no repeat delivery")
		check.call(not s.start_counsel(),"no counsel before review")
		var desired := ["hold","leave"]
		if "cut_mara" in first: desired.append("file")
		if "shelf_mara" in first: desired.append("seal")
		if "booth" in first: desired.append("host")
		var options := s.engineer_choices()
		desired.sort()
		options.sort()
		check.call(desired == options,"engineer choices match deliveries")
		for outcome: String in desired:
			for next: String in Book.LATER:
				if not first.has(next):
					_branch(first,pending,outcome,next)


func _branch(first: Array, pending: String, outcome: String, next: String) -> void:
	branches += 1
	var s := Session.new()
	s.execute(first,pending)
	check.call(s.resolve_engineer(outcome) and not s.resolve_engineer(outcome),"exactly one shift decision")
	var before := s.history()
	check.call(s.dispatch(next) and not s.dispatch(next),"exactly one follow-up")
	check.call(s.history().slice(0,before.size()) == before,"committed history preserved")
	var cut := first.has("cut_nia") or next == "cut_nia"
	var shelf := first.has("shelf_nia") or next == "shelf_nia"
	var slip := next == "receipt" and outcome == "seal"
	var case_file := next == "case" and outcome == "file"
	check.call(s.knows("nia","cut") == cut and s.knows("nia","shelf") == shelf,"recipient isolation")
	check.call(s.knows("nia","slip") == slip and s.knows("nia","case") == case_file,"conditional delivery")
	var access := ""
	match outcome:
		"file":
			if case_file or cut: access = "audit"
		"seal":
			if slip: access = "claim"
		"host":
			if cut or shelf: access = "witness"
		"hold":
			if shelf: access = "desk"
	var expected := ["decline"] if access.is_empty() else [access,"decline"]
	check.call(s.press_choices() == expected,"only warranted press options")
	for pick: String in expected:
		var attempt := Session.new()
		attempt.execute(first,pending)
		attempt.resolve_engineer(outcome)
		attempt.dispatch(next)
		check.call(attempt.history() == s.history(),"reproducible log")
		check.call(attempt.resolve_press(pick) and not attempt.resolve_press(pick),"resolve once")
		check.call(attempt.knows("nia","recording") == (pick != "decline"),"only retrieval grants recording")
		check.call(attempt.knows("mara","recording") == (pick=="witness"),"only a witness shares playback")
		check.call(attempt.knows("mara","father") == (pick=="witness"),"personal disclosure requires witness")
		if pick=="decline":
			check.call(attempt.start_counsel() and attempt.inspect_public_notice(),"adrian can inspect public board on refusal")
			check.call(attempt.resolve_counsel("retain") and not attempt.resolve_counsel("request"),"adrian can protect private notes")
			check.call(not attempt.knows("adrian","recording") and not attempt.knows("elias","notice"),"no private transfer")
		var seen := {}
		for event in attempt.history():
			for prior in event.causes:
				check.call(seen.has(prior),"no dangling or cyclic cause")
			check.call(not seen.has(event.id),"unique event IDs")
			seen[event.id] = true
		routes[pick] = routes.get(pick,0)+1


func _finales() -> void:
	var results := {}
	for has_tape in [true,false]:
		for legal in ["retain","request"]:
			for escape in ["lift","cradle"]:
				for recipient in ["open","escrow"]:
					for action in ["publish","protect"]:
						var s := Session.new()
						s.execute(["cut_mara"],"case")
						s.resolve_engineer("file")
						s.dispatch("case")
						s.resolve_press("audit" if has_tape else "decline")
						check.call(not s.prepare_exit(escape) and not s.reveal(),"no early contingency or survival")
						s.start_counsel()
						s.inspect_public_notice()
						s.resolve_counsel(legal)
						var before := s.history()
						check.call(not s.commit_broadcast(recipient) and not s.prepare_exit("invalid"),"no unsecured broadcast")
						check.call(s.prepare_exit(escape) and not s.prepare_exit(escape),"exit once")
						check.call(s.commit_broadcast(recipient) and not s.commit_broadcast(recipient),"broadcast once")
						check.call(s.knows("nia","order")==(legal=="request"),"register gates proof")
						if not has_tape and action=="publish":
							check.call(not s.publish(action) and s.ending.is_empty(),"no invented audio")
							continue
						check.call(s.publish(action) and not s.publish(action),"one editorial decision")
						check.call(s.reveal() and not s.reveal(),"survival once")
						check.call(s.history().slice(0,before.size())==before,"preserve earlier history")
						check.call(not s.knows("elias","recording") and not s.knows("adrian","recording"),"no new press leakage")
						var loaded := Save.decode(Save.encode(s,[1.0,-2.0,0.0,0.0]))
						check.call(not loaded.is_empty() and loaded.session.survived and loaded.session.history()==s.history(),"finale round trip")
						results[s.ending] = true
	check.call(results.size()==4,"four evidence outcomes")


func _backup() -> void:
	var s := Session.new()
	check.call(not s.execute(["cut_nia"],"receipt","cut_nia"),"no duplicate backup")
	check.call(not s.execute(["cut_mara"],"cut_nia","shelf_nia"),"no unconditional double delivery")
	check.call(s.execute(["cut_mara"],"case","shelf_nia"),"reserve backup")
	s.resolve_engineer("hold")
	check.call(s.delivery_for("case")=="shelf_nia" and s.dispatch("case"),"recount contingency")
	check.call(s.knows("nia","shelf") and not s.knows("nia","case"),"one delivery")
	check.call(s.authorize_press("desk") and not s.authorize_press("desk"),"clear the booth once")
	check.call(not s.knows("nia","recording") and s.resolve_press("decline"),"walk away after clearance")
	check.call(not s.knows("nia","recording") and not s.resolve_press("desk"),"no playback after withdrawal")
	var t := Session.new()
	t.execute(["cut_mara"],"case","shelf_nia")
	t.resolve_engineer("file")
	t.dispatch("case")
	check.call(t.knows("nia","case") and not t.knows("nia","shelf"),"success suppresses backup")
	var u := Session.new()
	u.execute(["cut_mara"],"case","shelf_nia")
	u.resolve_engineer("hold")
	u.dispatch("cut_nia")
	check.call(not u.knows("nia","shelf") and u.knows("nia","cut"),"revision supersedes contingency")

func _checkpoints() -> void:
	var session := Session.new()
	var pose := [1.3,-2.0,0.0,-0.1]
	session.execute(["cut_mara"],"receipt","shelf_nia")
	session.resolve_engineer("file")
	var raw := Save.encode(session,pose)
	var recovered := Save.decode(raw)
	check.call(not recovered.is_empty(),"restore revision boundary")
	if recovered.is_empty():
		return
	var restored: Session = recovered.session
	check.call(restored.backup=="shelf_nia" and restored.reserved=="receipt","restore both dependencies")
	check.call(restored.dispatch("case") and not restored.dispatch("case"),"resume revised delivery once")
	check.call(restored.authorize_press("audit"),"resume booth clearance")
	recovered = Save.decode(Save.encode(restored,pose))
	check.call(not recovered.is_empty() and recovered.session.authorized_press=="audit","resume booth")
	check.call(Save.decode(raw.left(70)).is_empty(),"reject truncated save")
	var altered: Dictionary = JSON.parse_string(raw.substr(64))
	altered.actions.append(["resolve_engineer","file"])
	var payload := JSON.stringify(altered)
	check.call(Save.decode(payload.sha256_text()+payload).is_empty(),"reject repeated committed action")
	altered.actions.pop_back()
	altered.knowledge.nia["cut"] = "first.cut_mara"
	payload = JSON.stringify(altered)
	check.call(Save.decode(payload.sha256_text()+payload).is_empty(),"reject forged knowledge")
