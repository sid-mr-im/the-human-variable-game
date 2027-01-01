extends SceneTree
const Bell := preload("res://scripts/architect/bell.gd")
var failures := 0

func check(ok: bool, why: String) -> void:
	if not ok:
		push_error(why)
		failures += 1

func _initialize() -> void:
	notebook_matrix()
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
		var automatic := 0
		var visits := 0
		var multiple := 0
		while s.scene!="end" and s.logbook.size()<100:
			if s.scene=="after": check(s.has("to_credits"),"credits before reveal")
			if not s.has("to_credits"):
				check(not s.line.contains("joint objection") and not s.line.contains("catch deck"),"spoiler")
			if s.scene=="last": check(s.line=="You were supposed to die.","message")
			for k in 2:
				if s.checks().is_empty(): break
				visits+=1
				var id0: String = s.checks().keys()[-1]
				check(s.play(id0) and not s.play(id0),"receipt "+id0)
				var reload := Bell.new()
				check(reload.decode(s.encode()) and reload.checks()==s.checks(),"room restore")
			check(not s.play("open_booth"),"no unauthorized booth")
			if s.scene in Bell.ROWS: pass
			elif s.cinematic(): automatic+=1
			elif s.choices.size()==1: single+=1
			else: multiple+=1
			var id: String = s.choices.keys()[0]
			for opt: String in s.choices:
				if opt in path.split(" "):
					id=opt
					break
			check(s.play(id),"invalid route")
			var copy := Bell.new()
			check(copy.decode(s.encode()) and copy.scene==s.scene and copy.mark==s.mark,"roundtrip "+s.scene)
		check(s.scene=="end","end")
		if not path.contains("petition"):
			var prior := s.logbook.duplicate()
			var a := prior.find("to_confront")
			var b := maxi(prior.find("own"),prior.find("hide"))
			check(a>b and b>=0,"historic bridge")
			prior = prior.slice(0,b+1)+prior.slice(a)
			var legacy := Bell.new()
			check(legacy.restore(prior) and legacy.scene=="end","legacy counteroperation bridge")
		if path.contains("petition"):
			check(s.has("run_item") and s.has("disqualify") and s.has("interrupt"),"institutional route")
		print("009 inputs ",s.logbook.size()," manual single ",single," auto ",automatic," physical checks ",visits," multiple outside notebook ",multiple)
	quit(1 if failures else 0)

func notebook_matrix() -> void:
	var total := 0
	var invalid := 0
	var patterns := {}
	for pair: Array in [["shift","index"],["shift","desk"],["desk","index"]]:
		var probe := Bell.new()
		for k: String in pair: probe.mark[k]=true
		var menu := probe.draft_options()
		for who: String in menu.arrange:
			for what: String in menu.material:
				for witness: String in menu.reserve:
					for follow: String in menu.condition:
						for spare: String in menu.fallback:
							for early in [false,true]:
								for copy in [false,true]:
									var s := Bell.new()
									s.scene="arrange"
									s.chapter=1
									s.mark=probe.mark.duplicate()
									s.page()
									var p := {"arrange":who,"material":what,"reserve":witness,"condition":follow,"fallback":spare}
									if not s.submit_plan(p,early,copy):
										check(what=="paystub" and copy and s.logbook.is_empty(),"bad rejection")
										invalid+=1
										continue
									total+=1
									check(s.play("to_turn") and s.play("to_mara"),"execution")
									patterns[str([s.blocked(),s.diverted(),s.choices.keys()])]=true
	print("Draft matrix ",total," accepted, ",invalid," rejected, ",patterns.size()," immediate response profiles")
	check(total==384 and invalid==64,"matrix")
