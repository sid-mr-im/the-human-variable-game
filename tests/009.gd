extends SceneTree
const Bell := preload("res://scripts/architect/bell.gd")
var failures := 0

func check(ok: bool, why: String) -> void:
	if not ok:
		push_error(why)
		failures += 1

func _initialize() -> void:
	var law := Bell.new()
	law.chapter=3
	law.scene="challenge"
	law.mark={"crew_check":true,"recount":true}
	law.page()
	check(not law.choices.has("disqualify"),"angry witness")
	law.mark.erase("recount")
	law.page()
	check(law.play("disqualify"),"witness cooperation")
	law.mark.merge({"joint":true,"trial":true})
	check(not law.verdict().contains("frozen"),"objection upheld")
	for early in [true,false]:
		var sample := Bell.new()
		sample.scene="arrange"
		sample.chapter=1
		sample.mark={"desk":true,"index":true}
		sample.page()
		var plan := {"arrange":"summon","material":"public","reserve":"records","condition":"notice","fallback":"source"}
		check(not sample.submit_plan({},false,false),"incomplete")
		plan.material="paystub"
		check(not sample.submit_plan(plan,false,true) and sample.logbook.is_empty(),"private wage claim")
		plan.material="public"
		check(sample.submit_plan(plan,early,true) and sample.blocked()!=early,"ordering")
		check(not sample.submit_plan(plan,early,true),"duplicate")
		check(sample.has("copy_nia"),"receipt")
	for path: String in ["challenge_record logs desk index summon public records notice law appeal board share petition expose run_item hold cert deal minutes_check disqualify names union reply_right interrupt veto warn","trim pad desk shift summon private records time source seal ring share trace quiet admit break hide names union voice veto stay","joke photo desk index summon public records notice law appeal board keep ask hold cert obey own trial editor order joint warn"]:
		var s := Bell.new()
		s.page()
		var single := 0
		while s.scene!="end" and s.logbook.size()<100:
			if s.scene=="after": check(s.has("to_credits"),"credits before reveal")
			if not s.has("to_credits"):
				check(not s.line.contains("joint objection") and not s.line.contains("catch deck"),"spoiler")
			if s.scene=="last": check(s.line=="You were supposed to die.","message")
			for k in 2:
				if s.checks().is_empty(): break
				var id0: String = s.checks().keys()[-1]
				check(s.play(id0) and not s.play(id0),"receipt "+id0)
				var reload := Bell.new()
				check(reload.decode(s.encode()) and reload.checks()==s.checks(),"room restore")
			check(not s.play("open_booth"),"no unauthorized booth")
			if s.choices.size()==1: single+=1
			var id: String = s.choices.keys()[0]
			for opt: String in s.choices:
				if opt in path.split(" "):
					id=opt
					break
			check(s.play(id),"invalid route")
			var copy := Bell.new()
			check(copy.decode(s.encode()) and copy.scene==s.scene and copy.mark==s.mark,"roundtrip "+s.scene)
		check(s.scene=="end","end")
		if path.contains("petition"):
			check(s.has("run_item") and s.has("disqualify") and s.has("interrupt"),"institutional route")
		print("009 inputs ",s.logbook.size()," single ",single)
	quit(1 if failures else 0)
