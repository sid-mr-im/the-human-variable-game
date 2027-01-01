extends SceneTree
const Field := preload("res://scripts/architect/field.gd")
const Film := preload("res://scripts/ui/field_film.gd")
func _initialize() -> void:
	var state := Field.new()
	assert(not state.commit("depart"))
	assert(not state.commit("nia"))
	for id in ["keys","officials","test","phone","nia","depart"]:
		assert(state.commit(id))
		assert(Field.restore(state.encode()).area==state.area)
	assert(not state.commit("depart"))
	assert(not Field.restore('{"format":"field-1","events":["depart"]}'))
	for row in Film.HISTORY:
		assert(row.size()>=4 and Film.seconds(row[3])>=2.6)
	for route: String in [
		"minutes book enter load presscopy file window ask_leon release receipt forward inez open_booth listen send",
		"family witness enter overhear leave window inspect_tag secure receipt fallback forward inez open_booth listen send",
		"copy enter presscopy reserve window consult release receipt forward rights log send"]:
		var fork = Field.restore(state.encode())
		for id: String in route.split(" "):
			assert(fork.commit(id),id)
			assert(Field.restore(fork.encode()).flags==fork.flags)
		assert(fork.area=="records")
		assert(fork.retained()==(not fork.has("copy")))
		assert(not fork.commit("listen"))
		assert(not fork.receipts.Nia.has(fork.receipts.Elias[0]))
		for path: String in [
			"privacy carbon petition post appeal advice confess contract offer authorization verify broadcast",
			"carbon clerk post appeal booking strike offer deal",
			"privacy carbon quiet appeal advice booking protect_worker recuse contract engineer offer authorization broadcast"]:
			var op = Field.restore(fork.encode())
			assert(not op.commit("post"))
			for id: String in path.split(" "):
				assert(op.commit(id),id)
			assert(op.area=="roof" and Field.restore(op.encode()).flags==op.flags)
			assert(op.has("ward")==op.has("post"))
			assert(op.has("holt")==op.has("confess"))
			if op.has("deal"): assert(not op.has("saye") and op.has("excluded"))
			if op.has("confess"): assert(op.has("saye"))
			assert(not op.commit("cut"))
			for close: String in ["bookings trace ruth joint celia warn","trace bookings record celia ruth cut"]:
				var last = Field.restore(op.encode())
				for id: String in close.split(" "):
					assert(last.commit(id),id)
				assert(last.area=="end" and last.exposure().Elias)
				assert(Field.restore(last.encode()).exposure()==last.exposure())
				assert(not last.commit("warn"))
	print("011 eighteen complete routes through Checkmate")
	print("011 apartment, film and three archive routes pass")
	quit()
