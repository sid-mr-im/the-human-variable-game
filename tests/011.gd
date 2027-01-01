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
	print("011 apartment and film pass")
	quit()
