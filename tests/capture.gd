extends SceneTree
## Optional graphical evidence. Run with tools/godot game --script res://tests/capture.gd

const Main := preload("res://scenes/world/main.tscn")
var game
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute("res://builds/checks")
	if not FileAccess.file_exists("res://builds/.gdignore"):
		var marker := FileAccess.open("res://builds/.gdignore", FileAccess.WRITE)
		if marker:
			marker.close()
	game = Main.instantiate()
	root.add_child(game)
	await _shot("opening")
	game.finish_opening()
	game._capture(true)
	await _shot("walk")
	game.player.position = Vector3(0,0,-2.55)
	await _shot("relay")
	game._open_relay()
	_press("cut_mara")
	_press("booth")
	_press("later_receipt")
	await _shot("plan")
	_press("commit")
	_press("host")
	await _shot("engineer")
	_press("commit")
	await _shot("revision")
	_press("later_shelf_nia")
	_press("commit")
	_press("witness")
	await _shot("press")
	_press("commit")
	await _shot("resolution")
	quit(1 if failed else 0)


func _press(id: String) -> void:
	var button := game.relay.find_child(id,true,false) as Button
	if not button or button.disabled:
		printerr("Unavailable control ", id)
		failed = true
		quit(1)
		return
	button.pressed.emit()


func _shot(id: String) -> void:
	for i in 4:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var result := img.save_png("res://builds/checks/%s.png" % id)
	if result != OK:
		failed = true
	print("Frame ", id, " ", img.get_size(), " ", error_string(result),
		" draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
