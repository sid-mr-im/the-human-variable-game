extends SceneTree

const Main := preload("res://scenes/world/main.tscn")
var failures := 0
var checks := 0
var game


func _initialize() -> void:
	_run.call_deferred()
	create_timer(30.0).timeout.connect(_timeout)


func _timeout() -> void:
	printerr("FAIL  test run stalled")
	quit(2)


func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL  ", description)


func _run() -> void:
	preload("res://tests/operation.gd").new().run(check)
	await _terrace()
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		# The audio mixer releases stopped streams on its next mix cycle.
		await create_timer(0.35).timeout
	print("CHECKS ", checks, "    FAILURES ", failures)
	quit(1 if failures else 0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _key(key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)


func _physical(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.shift_pressed = key == KEY_SHIFT and pressed
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _click() -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)


func _activate(id: String) -> void:
	await _frames(2)
	var button := game.relay.find_child(id,true,false) as Button
	if not button or button.disabled:
		check(false,"missing enabled control " + id)
		return
	var point := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion,true)
	for state in [true,false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = point
		click.pressed = state
		root.push_input(click,true)


func _interface() -> void:
	var player = game.player
	var session = game.operation
	var panel = game.relay
	var start: Vector3 = player.position
	var yaw: float = player.pivot.rotation.y
	var motion := InputEventMouseMotion.new()
	motion.screen_relative = Vector2(100,200)
	root.push_input(motion,true)
	Input.action_press("forward")
	await _frames(6)
	Input.action_release("forward")
	check(player.position == start and player.pivot.rotation.y == yaw,"modal blocks WASD and mouse look")
	check(panel._primary.disabled,"empty plan blocked")
	await _activate("cut_mara")
	await _activate("later_receipt")
	await _activate("backup_shelf_nia")
	_key(KEY_ESCAPE)
	check(player.enabled and game.captured,"return to exploration")
	_key(KEY_E)
	check(panel.first == ["cut_mara"] and panel.later == "receipt" and panel.alternate=="shelf_nia","draft survives closing")
	await _activate("commit")
	check(session.actor() == "mara" and game.mode == game.Mode.CUT,"Mara owns new input")
	_key(KEY_SPACE)
	_key(KEY_SPACE)
	check(game.eyes.current and player.enabled,"skip restores physical movement once")
	check(not game.can_interact(),"no remote interaction")
	player.position = Vector3(-3.3,0,1.7)
	_key(KEY_E)
	check(panel.station=="phone" and game.room.read.has("phone"),"physical phone interaction")
	await _activate("back")
	player.position = Vector3(0,0,-1.2)
	_key(KEY_E)
	check(panel._primary.disabled,"no preselected decision")
	_key(KEY_ESCAPE)
	check(panel.paused and not player.enabled,"participant cannot escape into Elias")
	_key(KEY_ESCAPE)
	await _activate("file")
	await _activate("commit")
	check(game.mode==game.Mode.CUT and not player.enabled,"transfer cut owns input")
	_key(KEY_SPACE)
	check(session.actor() == "elias" and session.transfer == "file","return to architect")
	await _activate("later_case")
	await _activate("commit")
	check(session.actor() == "nia" and session.press_choices() == ["audit","decline"],"revised delivery opens hearing")
	game._process(4.0)
	check(game.room and game.eyes.current and player.enabled,"natural press entrance")
	_physical(KEY_W,true)
	await _frames(110)
	_physical(KEY_W,false)
	await _frames(8)
	check(player.position.z < -0.4 and game.room.door.position.z < -3.6,"door stays at booth entrance")
	check(game.room.closest(player.position)=="decision","walk to desk from gallery entrance")
	player.position = Vector3(0,0,-3.0)
	_key(KEY_E)
	check(game.room.door_target>2 and not game.room.playback,"booth access does not grant recording")
	await _frames(70)
	_physical(KEY_W,true)
	await _frames(65)
	_physical(KEY_W,false)
	check(player.position.z < -4.5,"cross open booth threshold")
	_key(KEY_E)
	check(panel.station=="deck" and not session.knows("nia","recording"),"inspect empty transport without access")
	await _activate("back")
	player.position = Vector3(0,0,-1.2)
	_key(KEY_E)
	await _activate("audit")
	await _activate("commit")
	check(game.mode==game.Mode.WALK and session.authorized_press=="audit","hearing opens physical booth")
	check(not session.knows("nia","recording") and not game.room.playback,"access alone grants no tape")
	_physical(KEY_W,true)
	await _frames(100)
	_physical(KEY_W,false)
	await _frames(3)
	_key(KEY_E)
	await _activate("listen")
	check(game.room.playback and game.mode==game.Mode.CUT,"hearing starts deck once")
	_key(KEY_SPACE)
	check(not game.room and game.mode==game.Mode.RELAY,"skip returns to review")
	check(session.knows("nia","recording") and session.actor() == "review","UI end-to-end")
	var original = session.history()
	await _activate("adrian")
	check(session.actor()=="adrian" and session.mail().is_empty(),"counsel receives no participant mail")
	_key(KEY_SPACE)
	check(not session.resolve_counsel("request"),"require public notice")
	player.position = Vector3(-3.25,0,1.7)
	_key(KEY_E)
	check(session.file_checked and not session.inspect_file(),"file inspection is recorded once")
	await _activate("back")
	player.position = Vector3(0,0,-1.2)
	_key(KEY_E)
	check(session.knows("adrian","notice") and not session.knows("adrian","recording"),"counsel only knows public result")
	check(not session.inspect_public_notice(),"repeat inspection idempotent")
	await _activate("request")
	check(session.history().slice(0,original.size())==original and session.counsel_decision=="request","counsel appends to committed history")
	check(not session.start_counsel() and not session.resolve_counsel("retain"),"no duplicate counsel decision")
	await _activate("finale")
	await _activate("lift")
	await _activate("open")
	await _activate("broadcast")
	check(session.knows("nia","sender") and not session.knows("elias","recording"),"audit reveals sender without leaking private playback")
	await _activate("publish")
	check(game.mode==game.Mode.FINALE and session.ending=="proof","confrontation starts")
	_key(KEY_SPACE)
	check(game.finale.credits and not session.survived,"credits before survival")
	_key(KEY_SPACE)
	check(game.finale.reveal and session.survived,"skip to reveal")
	_key(KEY_SPACE)
	check(game.mode==game.Mode.RELAY and not game.finale,"postcredits review restores input")
	await _activate("replay")
	check(game.operation.history().is_empty() and session.survived,"final replay preserves previous run")
	await _activate("cut_mara")
	await _activate("later_case")
	await _activate("commit")
	_key(KEY_SPACE)
	player.position = Vector3(0,0,-1.2)
	_key(KEY_E)
	await _activate("leave")
	await _activate("commit")
	_key(KEY_SPACE)
	await _activate("commit")
	_key(KEY_SPACE)
	player.position = Vector3(0,0,-1.2)
	_key(KEY_E)
	await _activate("decline")
	await _activate("commit")
	_key(KEY_SPACE)
	await _activate("commit")
	await _frames(2)
	check(game.hud.stamp.text.ends_with("18:54") and player.enabled,"review returns at correct time")
	_key(KEY_E)
	await _activate("replay")
	check(game.operation != session and game.operation.history().is_empty(),"explicit fresh replay")
	check(session.knows("nia","recording"),"replay kept previous run intact")
	_key(KEY_ESCAPE)


func _furnishings() -> void:
	var actor = game.player
	for spot in [Vector3(4.0,0,0.3),Vector3(4.9,0,-3.1)]:
		actor.position = spot
		actor.velocity = Vector3.ZERO
		_physical(KEY_D,true)
		await _frames(46)
		_physical(KEY_D,false)
		await _frames(4)
		var boundary := 4.80 if spot.z>0 else 5.84
		check(absf(actor.position.x-boundary)<0.05,"bench or planter blocks traversal")
	actor.position = Vector3(4,0,5.5)
	await _frames(8)
	var distance: float = actor.camera.position.z
	check(distance<1.1,"camera retracts before canopy support")
	actor.position = Vector3(0,0,0)
	await _frames(2)
	check(actor.camera.position.z<3.3,"camera recovery eases after obstruction")
	await _frames(25)
	check(actor.camera.position.z>3.25,"camera returns to follow distance")
	game.elapsed = 22.0
	await _frames(3)
	check(not game.hud.controls.get_parent().visible and not game.hud.title.visible and not game.hud.message.visible,
		"opening and movement guidance clear after play")


func _terrace() -> void:
	game = Main.instantiate()
	root.add_child(game)
	var player = game.player
	await _frames(8)
	# Native window activation may precede the first rendered frame. Exercise the
	# normal click recovery path if the OS removed initial capture.
	if DisplayServer.get_name() != "headless" and not game.captured:
		_click()
		await _frames(2)
	check(game.opening.current and not player.enabled,"opening owns camera and input")
	_key(KEY_SPACE)
	await _frames(8)
	check(player.enabled and player.camera.current and game.hud.message.visible,"skip transfers control and message")
	check(player.is_on_floor() and absf(player.position.y) < 0.03,"floor under spawn")
	check(not game.can_interact(),"relay out of reach")
	_key(KEY_ESCAPE)
	var start: Vector3 = player.position
	_physical(KEY_W,true)
	check(Input.is_action_pressed("forward"),"physical W binding")
	await _frames(8)
	check(not game.captured and player.position.is_equal_approx(start),"released mouse stops motion")
	_click()
	await _frames(25)
	check(game.captured and player.position.z < start.z-0.75,"recapture and walk")
	_physical(KEY_SHIFT,true)
	check(Input.is_action_pressed("run"),"physical Shift binding")
	await _frames(20)
	check(player.velocity.length() > 5.4,"run speed")
	await _frames(100)
	_physical(KEY_W,false)
	_physical(KEY_SHIFT,false)
	await _frames(10)
	check(player.position.z > -7.3 and player.position.z < -6.85,"north rail blocks sprint")
	game.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(not game.captured and not player.enabled,"focus loss releases input")
	_click()
	var look := InputEventMouseMotion.new()
	look.screen_relative = Vector2(120,0)
	root.push_input(look,true)
	check(is_equal_approx(player.pivot.rotation.y,-0.3),"mouse yaw")
	player.pivot.rotation.y = 0
	player.look(Vector2(0,4000))
	check(is_equal_approx(player.arm.rotation.x,player.LOW),"lower pitch bound")
	player.look(Vector2(0,-4000))
	check(is_equal_approx(player.arm.rotation.x,player.HIGH),"upper pitch bound")
	player.look(Vector2(0,260))
	player.position = Vector3(0,0,7.0)
	await _frames(6)
	# Tilt towards ground to force a sweep against the low guardrail.
	player.look(Vector2(0,-240))
	await _frames(6)
	check(player.arm.get_hit_length() < 1.2,"camera retracts at ledge")
	player.position = Vector3(0,0,0)
	player.arm.rotation.x = -0.135
	await _frames(6)
	check(player.arm.get_hit_length() > 3.2,"camera returns at open ground")
	await _furnishings()
	player.position = Vector3(1.3,0,-1.25)
	_physical(KEY_W,true)
	await _frames(58)
	_physical(KEY_W,false)
	check(player.position.z > -3.11 and player.position.z < -2.95,"cannot walk through terminal")
	player.position = Vector3(0,0,-2.55)
	await _frames(8)
	check(game.can_interact() and game.hud.marker.visible,"reachable relay prompt")
	check(not game.hud.controls.get_parent().visible,"only one prompt at relay")
	_key(KEY_E)
	check(not player.enabled and not game.captured and game.mode == game.Mode.RELAY,"relay owns input")
	await _interface()
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
	game.queue_free()
	await process_frame
	game = Main.instantiate()
	root.add_child(game)
	game._process(game.INTRO_SECONDS+0.1)
	check(game.player.enabled and game.player.camera.current,"natural opening completion")
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
	game.queue_free()
	await process_frame
