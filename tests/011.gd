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
	print("011 apartment, film and three archive routes pass")
	quit()
