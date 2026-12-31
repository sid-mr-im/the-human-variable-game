extends Node3D

const World := preload("res://scripts/world/vesper.gd")
const Session := preload("res://scripts/architect/archive_operation.gd")
const Relay := preload("res://scripts/ui/relay.gd")
const INTRO_SECONDS := 5.2
const REACH := 2.05
enum Mode { OPENING, WALK, RELAY, CUT, FINALE }
const Finale := preload("res://scripts/world/finale_stage.gd")
var finale: Finale
var shot := 0
const Room := preload("res://scripts/world/transfer_room.gd")
const Soundscape := preload("res://scripts/core/soundscape.gd")
const Story := preload("res://scripts/architect/transfer_story.gd")
var room: Room
var sound := Soundscape.new()
var eyes := Camera3D.new()
var terrace_pose: Transform3D
var terrace_yaw := 0.0
var terrace_pitch := 0.0
var cut_length := 0.0
var beat := -1

@onready var player := $Elias
@onready var opening: Camera3D = $Opening
@onready var hud := $Interface/Hud
var mode := Mode.OPENING
var elapsed := 0.0
var captured := false
var operation := Session.new()
var relay := Relay.new()


func _ready() -> void:
	var keys := {"forward":KEY_W,"left":KEY_A,"back":KEY_S,"right":KEY_D,
		"run":KEY_SHIFT,"interact":KEY_E,"skip":KEY_SPACE}
	for action: String in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var key := InputEventKey.new()
			key.physical_keycode = keys[action]
			InputMap.action_add_event(action,key)
	$Interface.add_child(relay)
	relay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	relay.visible = false
	relay.exit_requested.connect(_close_relay)
	relay.stage_changed.connect(_transition)
	relay.finale_requested.connect(_start_finale)
	relay.counsel_requested.connect(_start_counsel)
	relay.booth_requested.connect(_open_booth)
	relay.volume_changed.connect(sound.volume)
	add_child(sound)
	sound.change(0)
	sound.volume(relay.volume)
	player.arm.add_child(eyes)
	eyes.fov = 72
	eyes.near = 0.045
	relay.replay_requested.connect(_replay)
	opening.make_current()
	_frame_opening(0.0)
	if OS.has_feature("web"):
		process_mode = Node.PROCESS_MODE_ALWAYS
		$Vesper.process_mode = Node.PROCESS_MODE_PAUSABLE
		player.process_mode = Node.PROCESS_MODE_PAUSABLE
		$Interface.process_mode = Node.PROCESS_MODE_PAUSABLE
		_capture(false)
		inspect_web = JavaScriptBridge.eval("location.search==='?qa'",true)
		JavaScriptBridge.eval("window.terraceReady()",true)
	else:
		_capture(true)


func _process(delta: float) -> void:
	if OS.has_feature("web"):
		get_tree().paused = not JavaScriptBridge.eval("window.terraceActive",true)
		if get_tree().paused:
			if sound.active:
				sound.suspend()
			return
		if not sound.active:
			sound.resume()
		if inspect_web: _report_web()
		if mode != Mode.RELAY and mode != Mode.FINALE:
			captured = JavaScriptBridge.eval("document.pointerLockElement===document.querySelector('canvas')",true)
			player.enabled = captured and mode == Mode.WALK
	sound.update(delta,player.get_real_velocity().length() if player.enabled else 0.0,mode==Mode.RELAY or mode==Mode.CUT or mode==Mode.FINALE)
	elapsed += delta
	if mode == Mode.FINALE:
		_frame_finale()
		return
	if mode == Mode.CUT:
		_frame_cut()
		return
	if room:
		room.face_target = player.position+Vector3.UP*1.48
		if mode == Mode.WALK:
			hud.indoor(room.prompt(player.position),captured,room.mara,room.counsel)
		return
	if mode == Mode.OPENING:
		_frame_opening(minf(elapsed/INTRO_SECONDS,1.0))
		if elapsed >= INTRO_SECONDS:
			finish_opening()
	if mode != Mode.RELAY:
		hud.update_view(mode == Mode.OPENING,elapsed,captured,can_interact(),
			player.camera,World.RELAY+Vector3.UP*1.94,Session.Book.TIMES[operation.stage])


func _frame_opening(progress: float) -> void:
	var t := smoothstep(0.0,1.0,progress)
	opening.global_position = Vector3(-2.7,3.15,-5.8).lerp(player.camera.global_position,t)
	opening.rotation = Vector3(0.057,-0.046,0).lerp(player.camera.global_rotation,t)
	opening.fov = lerpf(42.0,player.camera.fov,t)


func finish_opening() -> void:
	if mode != Mode.OPENING:
		return
	mode = Mode.WALK
	elapsed = INTRO_SECONDS
	player.camera.make_current()
	player.enabled = captured


func _capture(active: bool) -> void:
	captured = active
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.inRelay="+str(mode in [Mode.RELAY,Mode.FINALE]),true)
		if not active:
			JavaScriptBridge.eval("if(document.pointerLockElement) document.exitPointerLock()",true)
	else:
		if active:
			sound.resume()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if active else Input.MOUSE_MODE_VISIBLE
	player.enabled = active and mode == Mode.WALK


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		_capture(false)


func can_interact() -> bool:
	if mode != Mode.WALK or not captured:
		return false
	if room:
		return not room.closest(player.position).is_empty()
	return player.position.distance_to(World.RELAY) <= REACH


func _input(event: InputEvent) -> void:
	if OS.has_feature("web") and get_tree().paused:
		return
	if mode == Mode.RELAY:
		if event.is_action_pressed("ui_cancel"):
			relay.cancel()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel"):
		_capture(false)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_capture(true)
	elif mode == Mode.FINALE:
		if event.is_action_pressed("skip"):
			_next_finale()
	elif mode == Mode.CUT:
		if event.is_action_pressed("skip"):
			_finish_cut()
	elif mode == Mode.OPENING:
		if event.is_action_pressed("skip"):
			finish_opening()
	elif captured:
		if event is InputEventMouseMotion:
			player.look(event.screen_relative)
			hud.looked = hud.looked or event.screen_relative.length_squared() > 1.0
		elif event.is_action_pressed("interact") and can_interact():
			if room:
				var id := room.closest(player.position)
				if id == "door":
					if room.door_target > 0:
						return
					room.open_door()
					sound.cue("door")
					return
				if id == "notice":
					operation.inspect_public_notice()
				if id=="file":
					operation.inspect_file()
				if id in ["file","notice","index","shelf","phone","board"]:
					sound.cue("phone")
				relay.visit(id)
				room.read[id] = true
				if id=="decision":
					room.nameplate.hide()
					opening.position = Vector3(-0.3,1.55,-0.38)
					opening.look_at(Vector3(0.86,1.25,-2.13))
					opening.fov = 51
					opening.make_current()
			_open_relay()


func _open_booth() -> void:
	if not room or operation.authorized_press.is_empty():
		return
	room.open_door()
	sound.cue("door")
	_close_relay()


func _start_finale() -> void:
	if operation.ending.is_empty() or operation.survived or finale:
		return
	mode = Mode.FINALE
	relay.visible = false
	hud.visible = true
	_capture(false)
	terrace_pose = player.transform
	terrace_yaw = player.pivot.rotation.y
	terrace_pitch = player.arm.rotation.x
	player.indoor = true
	finale = Finale.new()
	add_child(finale)
	finale.setup(operation,player,opening,$Vesper)
	sound.change(Session.Stage.RESOLVED)
	shot = 0
	beat = -1
	elapsed = 0
	_frame_finale()


func _frame_finale() -> void:
	if elapsed >= Finale.STEP:
		shot += 1
		elapsed = 0
		if shot >= finale.lines.size():
			_next_finale()
			return
	finale.frame(shot,elapsed/Finale.STEP)
	if beat!=shot:
		beat = shot
		hud.subtitle(finale.lines[shot])
		if not finale.credits and shot==9:
			sound.cue("door")
		if not finale.credits and shot==13:
			sound.cue("step")
		if not finale.credits and shot==14:
			sound.target = -62
			sound.bed.volume_db = -44
		if not finale.credits and shot==16:
			sound.target = -14
			sound.bed.volume_db = -23
			if sound.music.playing:
				sound.music.seek(32.0)


func _next_finale() -> void:
	if mode != Mode.FINALE:
		return
	if finale.next_scene():
		elapsed = 0
		shot = 0
		beat = -1
		if finale.reveal:
			sound.change(Session.Stage.PLAN)
			sound.target = -22
			sound.cue("door")
		else:
			sound.bed.volume_db = -23
			sound.target = -15
		_frame_finale()
		return
	finale.restore()
	finale.queue_free()
	finale = null
	player.indoor = false
	player.transform = terrace_pose
	player.pivot.rotation.y = terrace_yaw
	player.arm.rotation.x = terrace_pitch
	player.camera.make_current()
	relay._refresh()
	_open_relay()


func _start_counsel() -> void:
	if operation.start_counsel():
		_transition()


func _transition() -> void:
	if room and room.counsel:
		_return_to_terrace()
		return
	relay.visible = false
	hud.visible = true
	mode = Mode.CUT
	elapsed = 0
	beat = -1
	_capture(captured)
	sound.change(operation.stage)
	if operation.stage in [Session.Stage.ENGINEER, Session.Stage.PRESS] or operation.counsel_active:
		_enter_room()
		cut_length = 3.8
		if not operation.mail().is_empty():
			sound.cue("phone")
	elif operation.stage == Session.Stage.REVISE:
		room.show_transfer()
		cut_length = 3.6
	else:
		cut_length = 11.0 if operation.knows("nia","recording") else 6.0
		if operation.knows("nia","recording"):
			room.open_door()
			room.play_reel()
			sound.cue("deck")
	opening.make_current()
	_frame_cut()


func _enter_room() -> void:
	terrace_pose = player.transform
	terrace_yaw = player.pivot.rotation.y
	terrace_pitch = player.arm.rotation.x
	$Vesper.visible = false
	$Vesper.body.process_mode = Node.PROCESS_MODE_DISABLED
	room = Room.new()
	room.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(room)
	room.setup(operation,$Vesper.body.finish)
	player.position = Vector3(0,0.02,3.8)
	player.velocity = Vector3.ZERO
	player.pivot.rotation.y = 0
	player.arm.rotation.x = -0.06
	player.figure.visible = false
	player.indoor = true


func _frame_cut() -> void:
	var t := smoothstep(0,1,elapsed/cut_length)
	var from := Vector3(-2.5,2.42,4.9)
	var to := Vector3(0,1.55,3.8)
	var focus := Vector3(0,1.25,-1.7)
	var line := "MARA VALE    /    TRANSFER ROOM    /    18:46\nDecide what leaves on Leon’s cart." if room.mara else "NIA    /    PRESS GALLERY    /    18:51\nFind a way to hear your father’s dispatch tape."
	var next_beat := 0
	if room.counsel:
		line = "ADRIAN    /    LEGAL RECORDS    /    18:56\nCompare the transfer register with your client’s file."
		if elapsed > 1.65:
			line = "Adrian   /   “Seven years. They’ve finally changed the form.\nThey’ve added a box for complaints.”"
			next_beat = 1
	elif operation.stage == Session.Stage.REVISE:
		from = Vector3(-2.7,1.47,0.3)
		to = Vector3(-1.8,1.55,-0.1)
		focus = Vector3(-0.6,1.1,-2.1)
		line = Story.transfer_reaction(operation)
		if operation.transfer != "hold":
			room.trolley.position.z = -2.1-t*2.6
			room.roll_cart(t)
			# A cutaway follows the cart. Leon stays at the loading station.
	elif operation.stage == Session.Stage.RESOLVED:
		from = Vector3(1.3,1.75,-4.48)
		to = Vector3(0.35,1.44,-4.91)
		focus = Vector3(0,1.41,-5.95)
		if room.playback:
			line = "DISPATCH   /   “Eastbank is still waiting.”"
			if elapsed > 2.7:
				line = "DISPATCH   /   “Keep the buses at the Exchange.”"
				next_beat = 1
			if elapsed > 5.4:
				line = Story.conclusion(operation)
				next_beat = 2
				if room.witness:
					focus = Vector3(-1.8,1.58,-5.35)
		else:
			line = Story.conclusion(operation)
			from = Vector3(-0.8,1.47,0.5)
			to = Vector3(-0.2,1.56,0)
			focus = Vector3(0.68,1.5,-2.13)
		if elapsed > cut_length-3.0:
			line = "18:56    /    LEGAL RECORDS    /    ADRIAN"
			next_beat = 3
	elif elapsed > 1.65:
		line = "Mara   /   “No messages. It’s just me and that cart.”" if operation.mail().is_empty() and room.mara else ("Nia   /   “Nothing on my phone. Let’s see what’s on the board.”" if operation.mail().is_empty() else operation.mail()[0])
		next_beat = 1
	if not room.counsel and operation.stage in [Session.Stage.ENGINEER,Session.Stage.PRESS]:
		focus = Vector3(0.85,1.5,-2.13)
	opening.position = from.lerp(to,t)
	opening.look_at(focus)
	opening.fov = lerpf(56,44,t)
	if beat != next_beat:
		hud.subtitle(line)
		beat = next_beat
	if elapsed >= cut_length:
		_finish_cut()


func _finish_cut() -> void:
	if mode != Mode.CUT:
		return
	if operation.stage in [Session.Stage.ENGINEER, Session.Stage.PRESS] or operation.counsel_active:
		mode = Mode.WALK
		eyes.make_current()
		if not OS.has_feature("web"):
			_capture(true)
		else:
			player.enabled = captured
		elapsed = 0
		return
	_return_to_terrace()


func _return_to_terrace() -> void:
	room.queue_free()
	room = null
	player.indoor = false
	player.transform = terrace_pose
	player.pivot.rotation.y = terrace_yaw
	player.arm.rotation.x = terrace_pitch
	player.camera.make_current()
	$Vesper.visible = true
	$Vesper.body.process_mode = Node.PROCESS_MODE_INHERIT
	sound.change(Session.Stage.REVISE)
	relay._refresh()
	_open_relay()


func _open_relay() -> void:
	mode = Mode.RELAY
	_capture(false)
	hud.visible = false
	if relay.session == null:
		relay.begin(operation)
	relay.visible = true


func _close_relay() -> void:
	relay.visible = false
	mode = Mode.WALK
	hud.visible = true
	if room:
		eyes.make_current()
		if room.nameplate:
			room.nameplate.show()
	_capture(not OS.has_feature("web"))


func _replay() -> void:
	if operation.stage == Session.Stage.RESOLVED:
		operation = Session.new()
		sound.change(0)
		relay.begin(operation)


# Opt-in read-only browser test probes. No knowledge, plans or setters are exported.
var inspect_web := false
var probe_ticks := 0
func _report_web() -> void:
	probe_ticks += 1
	if probe_ticks%4 != 0:
		return
	var buttons := {}
	if mode == Mode.RELAY:
		for item: Button in relay.find_children("*","Button",true,false):
			if item.is_visible_in_tree() and not item.disabled:
				var center := item.get_global_rect().get_center()/relay.size
				buttons[item.name] = [center.x,center.y]
	var info := {"mode":mode,"door":room.door.position.x if room and room.door else 0.0,"shot":shot,"chapter":("reveal" if finale.reveal else ("credits" if finale.credits else "confrontation")) if finale else "","station":room.closest(player.position) if room else "",
		"audio":sound.music.get_playback_position(),"yaw":player.pivot.rotation.y,
		"y":player.position.y,"w":Input.is_action_pressed("forward"),
		"collisions":player.get_slide_collision_count(),"x":player.position.x,
		"z":player.position.z,"stage":operation.stage,
		"fps":Engine.get_frames_per_second(),"frame":Engine.get_frames_drawn(),"captured":captured,"near":can_interact(),"speed":player.velocity.length(),"buttons":buttons}
	JavaScriptBridge.eval("window.thv="+JSON.stringify(info),true)
