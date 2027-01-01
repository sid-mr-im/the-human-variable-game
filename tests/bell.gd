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
				check(s.has("to_catch") and s.has("to_credits"),"unearned survival")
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
