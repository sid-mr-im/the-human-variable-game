extends SceneTree
const Bell := preload("res://scripts/architect/bell.gd")
var reached := {}
var verdicts := {}
var failed := false

func check(ok: bool, reason: String) -> void:
	if not ok:
		failed = true
		push_error(reason)

func _initialize() -> void:
	examples()
	var rng := RandomNumberGenerator.new()
	rng.seed = 711
	for n in 1200:
		var s := Bell.new()
		s.page()
		while s.scene != "end" and s.logbook.size()<90:
			if s.choices.is_empty():
				check(false,s.scene)
				break
			if s.scene=="press":
				check(not s.choices.has("listen") or (s.has("share") and not s.blocked() and not s.has("release")),"leaked tape")
			if s.scene=="roof":
				check(s.choices.has("order")==s.has("cert"),"missing certification")
			if s.scene=="after":
				check(s.has("to_letter") and (s.has("decoy") or s.has("risk")) and s.has("to_credits"),"unearned survival")
			if s.scene=="fallback" and n==0 and not reached.has("revision"):
				var before := s.logbook.slice(0,s.draft)
				check(s.revise() and s.logbook==before and s.scene=="arrange","draft")
				reached.revision = true
			var id: String = s.choices.keys()[rng.randi_range(0,s.choices.size()-1)]
			reached[id] = true
			check(s.play(id),id)
			check(not s.play(id),"duplicate "+id)
		verdicts[s.verdict()] = true
		if n%10==0:
			var other := Bell.new()
			check(other.decode(s.encode()) and other.mark==s.mark,"save")
			check(not Bell.new().decode(s.encode()+"!"),"tamper")
			for i in 5:
				var replay := Bell.new()
				check(replay.restore(s.logbook,i) and replay.scene==Bell.ENTRY[i],"replay")
	for key in ["trace","listen","appeal","joint","veto","refuse","cert","release","seal","protect","swap","cancel","order"]:
		check(reached.has(key),key)
	check(verdicts.size()==4,"outcomes")
	print("BELL 1200 runs ",reached.size()," actions ",verdicts.size()," verdicts")
	quit(1 if failed else 0)

# Construct a trace from preferences without reading any future result.
func route(preference: String, target: String) -> Bell:
	var s := Bell.new()
	s.page()
	while s.scene!=target and s.scene!="end" and s.logbook.size()<90:
		var chosen: String = s.choices.keys()[0]
		for key in preference.split(" "):
			if s.choices.has(key):
				chosen = key
				break
		s.play(chosen)
	return s

func examples() -> void:
	var hold := route("desk index summon public records notice law appeal board share","press")
	check(hold.blocked() and hold.has("posted") and hold.choices.has("appeal_hold") and not hold.choices.has("listen"),"opposition preserved reel")
	var private := route("pad shift desk porter private records time law seal ring share","press")
	check(private.has("claim") and private.choices.has("listen") and private.choices.has("trace"),"claim delivered")
	var unseen := route("pad shift desk porter private records time law seal board keep","press")
	check(not unseen.has("claim") and not unseen.choices.has("trace") and not unseen.choices.has("listen"),"unseen private seal")
	var moved := route("shift desk summon paystub witness time source release board swap","press")
	check(not moved.choices.has("meet") and not moved.choices.has("listen"),"revised only future")
	var earlier := moved.encode()
	check(not moved.revise() and moved.encode()==earlier,"no editing after transfer")
	var first := route("shift desk porter private records time law seal ring share listen quiet hold cert order trial joint","after")
	var second := route("shift desk porter private records time law seal ring share listen quiet hold cert order trial union veto","after")
	check(first.verdict()!=second.verdict(),"Adrian can defeat the plan")

