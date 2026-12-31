extends SceneTree
## Reproducible evidence. Use --fixed-fps 30 --script res://tests/terrace_views.gd -- before|after|motion
const Main := preload("res://scenes/world/main.tscn")
var game
var folder: String
var failed := false
var lens := Camera3D.new()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var mode: String = args[0] if args.size() else "after"
	if DisplayServer.get_name() == "headless" or mode not in ["before","after","motion"]:
		quit(2)
		return
	folder = "res://builds/002a/"+mode+"/"
	DirAccess.make_dir_recursive_absolute(folder)
	game = Main.instantiate()
	root.add_child(game)
	game.add_child(lens)
	game._capture(true)
	if mode == "motion":
		await _motion()
	else:
		await _views()
	quit(1 if failed else 0)


func _views() -> void:
	await _shot("01_opening")
	game.finish_opening()
	for warmup in 10: await RenderingServer.frame_post_draw
	game._capture(true)
	var player = game.player
	game.elapsed = 25
	Input.action_press("forward")
	for i in 10:
		await RenderingServer.frame_post_draw
	await _shot("02_walk")
	Input.action_release("forward")
	for i in 18:
		await RenderingServer.frame_post_draw
	player.position = Vector3(0,0,3.35)
	game.hud.hide()
	await _detail("03_portrait",Vector3(0.47,1.57,2.16),Vector3(0,1.50,3.35),36)
	await _detail("04_profile",Vector3(3.4,1.12,3.35),Vector3(0,0.91,3.35),36)
	await _detail("05_relay",Vector3(2.17,1.52,-1.78),Vector3(1.3,0.82,-3.6),44)
	await _detail("06_paving",Vector3(2.72,0.84,-1.84),Vector3(3.5,0,-3.54),49)
	await _detail("07_foliage",Vector3(-4.58,1.46,-0.32),Vector3(-7.55,1.98,-3.1),61)
	player.position = Vector3(0,0,-0.5)
	player.figure.rotation.y = PI
	await _detail("08_reverse",Vector3(0,1.8,-3.92),Vector3(0,1.43,1),57)
	player.position = Vector3(0,0,-2.55)
	player.figure.rotation.y = 0
	player.camera.make_current()
	game.hud.show()
	await _shot("09_interaction")
	game.hud.hide()
	await _detail("10_sunset",Vector3(-2,2.4,-6.93),Vector3(-2,9,-110),40)
	# Same world-space angle independent of gameplay camera changes.
	player.position = Vector3(0,0,3.35)
	await _detail("11_fixed",Vector3(0,1.84,6.71),Vector3(0,1.36,2.1),55)


func _detail(id: String, eye: Vector3, target: Vector3, angle: float) -> void:
	lens.fov = angle
	lens.look_at_from_position(eye,target)
	lens.make_current()
	await _shot(id)


func _shot(id: String) -> void:
	for i in 6:
		await RenderingServer.frame_post_draw
	_save(id)


func _save(id: String) -> void:
	if root.get_texture().get_image().save_png(folder+id+".png") != OK:
		printerr("Could not capture ",id)
		failed = true


func _motion() -> void:
	game.finish_opening()
	for warmup in 10: await RenderingServer.frame_post_draw
	game._capture(true)
	game.elapsed = 25
	# Keep physical mouse events and OS capture changes out of the scripted camera path.
	game.set_process_input(false)
	game.player.pivot.rotation.y = 0
	game.player.arm.rotation.x = -0.112
	game.hud.hide()
	for i in 180:
		game.player.enabled = true
		if i in [15,48,64,125,153,179]:
			print("Motion ",i," ",game.player.position," ",game.player.velocity)
		if (i>=15 and i<64) or (i>=125 and i<153):
			Input.action_press("forward")
		else:
			Input.action_release("forward")
		if i>=48 and i<64:
			Input.action_press("run")
		else:
			Input.action_release("run")
		if i==64 and game.player.position.z>0: failed = true
		if i >= 72 and i < 125:
			game.player.look(Vector2(-PI / (53.0*0.0025),0))
		await RenderingServer.frame_post_draw
		_save("%04d" % i)
