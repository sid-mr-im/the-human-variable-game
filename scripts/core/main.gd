extends Node3D

const World := preload("res://scripts/world/vesper.gd")
const Session := preload("res://scripts/architect/archive_operation.gd")
const Relay := preload("res://scripts/ui/relay.gd")
const Prologue := preload("res://scripts/ui/prologue.gd")
const Checkpoint := preload("res://scripts/architect/checkpoint.gd")
const INTRO_SECONDS := Prologue.DURATION + 3.6
var comic := Prologue.new()
var reduced := false
var saved := {}
var replaying := false
var saved_count := -1
var travel := false
var departure := Transform3D.IDENTITY
var arrival: Node3D
var shutter := ColorRect.new()
var travel_time := 0.0
const Staff := preload("res://scripts/player/staff.gd")
const CAST := {
	"mara": preload("res://assets/characters/mara.glb"),
	"nia": preload("res://assets/characters/nia.glb"),
	"adrian": preload("res://assets/characters/adrian.glb")
}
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
var bell: Control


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
	relay.volume_changed.connect(_volume_changed)
	relay.committed.connect(_save)
	comic.line_changed.connect(sound.speak)
	relay.dialogue.connect(sound.speak)
	$Interface.add_child(shutter)
	shutter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shutter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shutter.color = Color("07141d")
	shutter.hide()
	$Interface.add_child(comic)
	comic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
		if JavaScriptBridge.eval("window.bellMode",true):
			bell = preload("res://scripts/ui/field_stage.gd").new()
			bell.sound = sound
			$Interface.add_child(bell)
			bell.hide()
			$Vesper.body.process_mode = Node.PROCESS_MODE_DISABLED
			player.disable_mode = CollisionObject3D.DISABLE_MODE_KEEP_ACTIVE
			player.process_mode = Node.PROCESS_MODE_DISABLED
			player.figure.hide()
			$Vesper.environment.ambient_light_energy = 0.32
			$Vesper.environment.ambient_light_color = Color("9baebd")
			bell.apply_quality()
			bell.load_slot()
			comic.hide()
			hud.hide()
			$Vesper.hide()
			sound.music.stream = null
			# Compile the actual sets behind the loading plate, never on a decision.
			for set_id: String in ["walk","mara","press","adrian"]:
				_bell_view(set_id,true)
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
			_bell_view("",true)
			# Compile the terrace skyline before control passes to a player.
			$Vesper.show()
			opening.position = Vector3(0,1.53,3.8)
			opening.rotation = Vector3(-0.16,0,0)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			$Vesper.hide()
		else:
			_load_menu()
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
		var action: String = JavaScriptBridge.eval("window.menuAction",true)
		if not action.is_empty():
			JavaScriptBridge.eval("window.menuAction=''",true)
			_enter_game(action)
		if not sound.active:
			sound.resume()
		if bell:

			sound.update(delta,player.velocity.length(),false)
			return
		if inspect_web: _report_web()
		if mode != Mode.RELAY and mode != Mode.FINALE:
			captured = JavaScriptBridge.eval("document.pointerLockElement===document.querySelector('canvas')",true)
			player.enabled = captured and mode == Mode.WALK
	sound.update(delta,player.get_real_velocity().length() if player.enabled else 0.0,mode==Mode.RELAY or mode==Mode.CUT or mode==Mode.FINALE)
	elapsed += delta
	if not room and mode in [Mode.OPENING,Mode.WALK] and $Vesper.visible:
		$Vesper.evening(clampf((elapsed-Prologue.PRESENT)/160.0,0,1))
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
		comic.frame(elapsed,reduced)
		if elapsed >= Prologue.PRESENT-4.3 and beat < 0:
			beat = 0
			sound.cue("deck")
		_frame_opening(clampf((elapsed-Prologue.PRESENT)/16.3,0,1))
		hud.visible = elapsed >= Prologue.PRESENT and elapsed < Prologue.DURATION
		if elapsed >= Prologue.PRESENT+2.0 and beat < 1:
			beat = 1
			sound.cue("phone")
		if elapsed >= INTRO_SECONDS:
			finish_opening()
	if mode != Mode.RELAY:
		hud.update_view(mode == Mode.OPENING,maxf(0,elapsed-Prologue.PRESENT) if mode == Mode.OPENING else maxf(5.2,elapsed-Prologue.DURATION),captured,can_interact(),
			player.camera,World.RELAY+Vector3.UP*1.94,Session.Book.TIMES[operation.stage])


func _frame_opening(progress: float) -> void:
	var t := 1.0 if reduced else smoothstep(0.0,1.0,progress)
	opening.global_position = Vector3(-2.7,2.6,0.6).lerp(player.camera.global_position,t)
	var focus := (World.RELAY+Vector3.UP*1.65).lerp(player.camera.global_position-player.camera.global_basis.z*8,t)
	var portrait := smoothstep(0.2,0.52,t)*(1.0-smoothstep(0.52,0.94,t))
	opening.look_at(focus.lerp(player.global_position+Vector3.UP*1.6,portrait*0.64))
	if t >= 1.0:
		opening.global_transform = player.camera.global_transform
	opening.fov = lerpf(42.0,player.camera.fov,t)


func finish_opening() -> void:
	if mode != Mode.OPENING:
		return
	mode = Mode.WALK
	comic.hide()
	hud.visible = true
	sound.stop_speech()
	elapsed = Prologue.DURATION+5.2
	_save()
	player.camera.make_current()
	player.enabled = captured


func _capture(active: bool) -> void:
	if bell: return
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
	if bell: return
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
				_save()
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
	_save()
	room.open_door()
	sound.cue("door")
	_close_relay()


func _start_finale() -> void:
	sound.stop_speech()
	if operation.ending.is_empty() or operation.survived or finale:
		return
	_save()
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
	var step := maxf(Finale.STEP,sound.duration(finale.lines[shot])+0.45)
	if elapsed >= step:
		shot += 1
		elapsed = 0
		if shot >= finale.lines.size():
			_next_finale()
			return
	finale.speaker = sound.spoken
	finale.frame(shot,elapsed/step)
	if beat!=shot:
		beat = shot
		hud.subtitle(finale.lines[shot])
		sound.speak(finale.lines[shot])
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



func _next_finale() -> void:
	if mode != Mode.FINALE:
		return
	if finale.next_scene():
		elapsed = 0
		shot = 0
		beat = -1
		if finale.reveal:
			_save()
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
	sound.stop_speech()
	if room and room.counsel:
		_save()
		_return_to_terrace()
		return
	relay.visible = false
	hud.visible = true
	mode = Mode.CUT
	elapsed = 0
	beat = -1
	_capture(captured)
	sound.change(operation.stage)
	_save()
	if operation.stage in [Session.Stage.ENGINEER, Session.Stage.PRESS] or operation.counsel_active:
		departure = player.camera.global_transform
		travel = not reduced
		travel_time = 3.2 if travel else 0.0
		_enter_room()
		cut_length = (10.0 if operation.counsel_active else 6.0) + travel_time
		if travel:
			shutter.show()
			$Vesper.show()
			player.transform = terrace_pose
			room.hide()
			player.figure.show()
			arrival = Staff.new()
			room.add_child(arrival)
			arrival.setup(CAST[operation.actor()],1.74)
			arrival.position = Vector3(0,0.02,3.8)
			arrival.rotation.y = PI
			arrival.attentive = true
			arrival.aim = Vector3(-1.8,0.9,2.3)
		if not operation.mail().is_empty():
			sound.cue("phone")
	elif operation.stage == Session.Stage.REVISE:
		room.show_transfer()
		cut_length = maxf(3.6,sound.duration(Story.transfer_reaction(operation))+0.6)
	else:
		cut_length = 7.3+sound.duration(Story.conclusion(operation)) if operation.knows("nia","recording") else 5.0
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


func _travel_frame() -> void:
	shutter.modulate.a = smoothstep(2.87,3.2,elapsed)
	var t := smoothstep(0,1,elapsed/1.25)
	var start := departure.origin
	var destination := World.TOWER + Vector3(0,37,26)
	if elapsed < 1.25:
		opening.global_transform = departure
		opening.position = start.lerp(start+Vector3(-3,6,4),t)
		var target := terrace_pose.origin+Vector3.UP*1.45
		var direction := (target-opening.position).normalized()
		var destination_direction := (World.TOWER+Vector3.UP*37-opening.position).normalized()
		opening.look_at(opening.position+direction.slerp(destination_direction,t))
		opening.fov = lerpf(player.camera.fov,54,t)
	else:
		var flight := smoothstep(0,1,(elapsed-1.25)/1.95)
		opening.position = (start+Vector3(-3,6,4)).lerp(destination,flight)
		opening.position.y += sin(flight*PI)*18
		opening.look_at(World.TOWER+Vector3.UP*37)
		opening.fov = lerpf(54,34,flight)
	if beat != 0:
		beat = 0
		hud.subtitle("VESPER    /    BROADCAST TOWER")


func _frame_cut() -> void:
	if travel and elapsed < travel_time:
		_travel_frame()
		return
	if travel:
		travel = false
		$Vesper.hide()
		player.figure.hide()
		room.show()
		player.position = Vector3(0,0.02,3.8)
		beat = -1
	var local_time := elapsed-travel_time
	var t := smoothstep(0,1,local_time/(cut_length-travel_time))
	var from := Vector3(-2.5,2.42,4.9)
	var to := Vector3(0,1.55,3.8)
	var focus := Vector3(0,1.25,-1.7)
	var line := "Mara Vale    ·    Transfer room    ·    18:46\n“Leon, give me a minute. Once I sign, the cart goes.”" if room.mara else "Nia    ·    Press gallery    ·    18:51    ·    Thought\n“They blamed Dad. I want to hear what he actually said.”"
	var next_beat := 0
	if room.counsel:
		line = "Adrian    ·    Legal records    ·    18:56\n“I told him to settle. Tonight I can still save the register.”"
		if local_time > 4.9:
			line = "Adrian\n“Seven years. They’ve finally changed the form.\nThey’ve added a box for complaints.”"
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
			line = "Dispatcher   ·   Recording\n“Eastbank is still waiting.”"
			if elapsed > 2.7:
				line = "Control   ·   Recording\n“Keep the buses at the Exchange.”"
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
		if elapsed > cut_length-1.4:
			line = "18:56    /    LEGAL RECORDS    /    ADRIAN"
			next_beat = 3
	elif local_time > 4.0:
		line = "Mara\n“No messages. It’s just me and that cart.”" if operation.mail().is_empty() and room.mara else ("Nia\n“Nothing on my phone. Let’s see what’s on the board.”" if operation.mail().is_empty() else "Incoming message\n"+operation.mail()[0])
		next_beat = 1
	if not room.counsel and operation.stage in [Session.Stage.ENGINEER,Session.Stage.PRESS]:
		focus = Vector3(0.85,1.5,-2.13)
	if arrival:
		var approach := smoothstep(0,1,local_time/3.25)
		opening.position = Vector3(1.35,1.74,1.25).lerp(eyes.global_position+Vector3(0,0,0.19),approach)
		opening.look_at(Vector3(0,1.55,3.8))
		opening.fov = lerpf(61,eyes.fov,approach)
		if local_time > 2.7:
			arrival.aim = Vector3(0,1.55,0)
		shutter.modulate.a = maxf(1-smoothstep(0,0.3,local_time),1-smoothstep(0.0,0.24,absf(local_time-3.25)))
		if local_time >= 3.25:
			arrival.hide()
			opening.global_transform = eyes.global_transform
			opening.fov = eyes.fov
	elif reduced:
		opening.position = from
		opening.look_at(focus)
		opening.fov = 58
	else:
		opening.position = from.lerp(to,t)
		opening.look_at(focus)
		opening.fov = lerpf(56,44,t)
	if beat != next_beat:
		hud.subtitle(line)
		sound.speak(line)
		beat = next_beat
	if elapsed >= cut_length:
		_finish_cut()


func _finish_cut() -> void:
	if mode != Mode.CUT:
		return
	sound.stop_speech()
	shutter.hide()
	if operation.stage in [Session.Stage.ENGINEER, Session.Stage.PRESS] or operation.counsel_active:
		travel = false
		travel_time = 0
		$Vesper.hide()
		room.show()
		player.position = Vector3(0,0.02,3.8)
		player.figure.hide()
		if arrival:
			arrival.queue_free()
			arrival = null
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
	_save()
	mode = Mode.RELAY
	_capture(false)
	hud.visible = false
	if relay.session == null:
		relay.begin(operation)
	relay.visible = true
	if operation.stage == Session.Stage.PLAN:
		sound.speak("Elias\n“Mara runs the transfer. She’ll protect her crew. A signed report puts her name on the record.”")
	elif operation.stage == Session.Stage.REVISE:
		sound.speak("Elias\n“The desk closes soon. Can Nia use what I queued?”")


func _close_relay() -> void:
	sound.stop_speech()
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
		replaying = true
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
	var info := {"speaker":sound.spoken,"speech":sound.speech.get_playback_position(),"elapsed":elapsed,"travel":travel,"mode":mode,"door":room.door.position.x if room and room.door else 0.0,"shot":shot,"chapter":("reveal" if finale.reveal else ("credits" if finale.credits else "confrontation")) if finale else "","station":room.closest(player.position) if room else "",
		"audio":sound.music.get_playback_position(),"yaw":player.pivot.rotation.y,
		"y":player.position.y,"w":Input.is_action_pressed("forward"),
		"collisions":player.get_slide_collision_count(),"x":player.position.x,
		"z":player.position.z,"stage":operation.stage,
		"fps":Engine.get_frames_per_second(),"frame":Engine.get_frames_drawn(),"captured":captured,"near":can_interact(),"speed":player.velocity.length(),"buttons":buttons}
	JavaScriptBridge.eval("window.thv="+JSON.stringify(info),true)


func _load_menu() -> void:
	var warning := ""
	var slot := -1
	for index in 2:
		var raw: String = JavaScriptBridge.eval("window.loadCampaign(%d)" % index,true)
		if raw.is_empty():
			continue
		saved = Checkpoint.decode(raw)
		if not saved.is_empty():
			slot = index
			break
		warning = "Save damaged. No valid checkpoint found."
	if slot == 1:
		warning = "Recovered the previous checkpoint."
	var complete: bool = slot >= 0 and saved.session.survived
	var cursor_needed: bool = slot >= 0 and saved.session.actor() in ["elias","review"] and saved.session.stage != Session.Stage.PLAN
	JavaScriptBridge.eval("window.menuReady(%d,%s,%s,%s)" % [slot,str(complete),JSON.stringify(warning),str(cursor_needed)],true)


func _volume_changed(value: float) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.write('thv.volume',String(%f))" % value,true)


func _enter_game(action: String) -> void:
	reduced = JavaScriptBridge.eval("document.querySelector('#motion').checked",true)
	sound.dialogue_volume(JavaScriptBridge.eval("Number(document.querySelector('#dialogue').value)",true))
	relay.volume = JavaScriptBridge.eval("Number(document.querySelector('#volume').value)",true)
	sound.volume(relay.volume)
	if bell:
		bell.launch(action)
		return
	if action == "resume":
		return
	replaying = action == "replay"
	if action != "continue":
		_save()
		return
	operation = saved.session
	saved_count = operation.actions.size()
	var pose: Array = saved.pose
	player.position = Vector3(pose[0],0.015,pose[1])
	player.pivot.rotation.y = pose[2]
	player.arm.rotation.x = pose[3]
	comic.hide()
	hud.visible = true
	sound.stop_speech()
	elapsed = Prologue.DURATION+5.2
	if operation.stage == Session.Stage.PLAN:
		finish_opening()
		return
	relay.begin(operation)
	sound.change(operation.stage)
	if operation.actor() in ["mara","nia","adrian"]:
		_enter_room()
		if operation.stage == Session.Stage.PRESS and not operation.authorized_press.is_empty():
			room.open_door()
		mode = Mode.CUT
		_finish_cut()
	elif not operation.ending.is_empty() and not operation.survived:
		_start_finale()
	else:
		player.camera.make_current()
		_open_relay()


func _save() -> void:
	if not OS.has_feature("web") or replaying or saved_count == operation.actions.size():
		return
	var pos: Vector3 = terrace_pose.origin if room else player.position
	var yaw: float = terrace_yaw if room else player.pivot.rotation.y
	var pitch: float = terrace_pitch if room else player.arm.rotation.x
	var raw := Checkpoint.encode(operation,[pos.x,pos.z,wrapf(yaw,-PI,PI),pitch])
	if JavaScriptBridge.eval("window.saveCampaign("+JSON.stringify(raw)+")",true):
		saved_count = operation.actions.size()
	else:
		hud.storage_warning()

# This session only furnishes a set. Bell owns every decision and receipt.
var bell_move: Tween
var bell_figure: Staff
var last_set := ""
var bell_rooms := {}
var bell_people := {}
var eye_level := 1.58
var stride := 0.0
var lean := 0.0
func _bell_view(scene: String, instant: bool) -> void:
	player.velocity = Vector3.ZERO
	waypoint = ""
	if scene in ["pay","lists"] and room and last_set=="walk":
		if bell_move: bell_move.kill()
		last_set = scene
		return
	if room and (scene==last_set or (scene=="before_booth" and last_set=="press")) and scene in ["mara","press","adrian","before_booth"]:
		last_set = scene
		if scene=="before_booth" and bell.run.has("open_booth"):
			room.open_door()
			room.playback = bell.run.has("start_deck")
			if room.playback: sound.cue("deck")
		return
	if bell_move: bell_move.kill()
	angle = 0
	near_action = ""
	var old_set := last_set
	last_set = scene
	if scene in ["lists","pay","walk"] and old_set in ["lists","pay","walk"] and room:
		var sign_side := 1 if scene=="lists" else -1
		var stop := Vector3(0,1.6,3.8) if scene=="walk" else Vector3(sign_side*2.42,1.56,2.96)
		var focus := Vector3(0.72,0.58,-2.2) if scene=="walk" else Vector3(sign_side*3.8,0.8,1.7)
		var origin := opening.global_transform
		var destination := Transform3D(Basis(),stop).looking_at(focus)
		if bell_figure: bell_figure.hide()
		player.figure.hide()
		bell_move = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
		bell_move.tween_property(opening,"global_transform",destination,0.01 if instant else origin.origin.distance_to(stop)/2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		return
	if bell_figure:
		bell_figure.hide()
		bell_figure = null
	if room:
		room.hide()
		room.process_mode = Node.PROCESS_MODE_DISABLED
		room = null
	$Vesper.hide()
	player.figure.hide()
	opening.make_current()
	var shoulder := -1.0 if scene in ["adrian","walk"] else 1.0
	eye_level = float({"press":1.52,"before_booth":1.52,"mara":1.61,"adrian":1.69,"walk":1.67}.get(scene,1.58))
	var start := Vector3(shoulder*1.85,eye_level+0.18,4.79)
	var end := Vector3(0,eye_level+0.02,3.8)
	var target := end+Vector3(0,-0.784,-6)
	if scene in ["before_booth","mara","press","adrian","walk","lists","pay"]:
		player.global_position = Vector3(0,0.02,3.8)
		var set_state := Session.new()
		if scene=="adrian":
			set_state.stage = Session.Stage.RESOLVED
			set_state.counsel_active = true
			target.x = 0
		else:
			set_state.stage = Session.Stage.PRESS if scene in ["press","before_booth"] else Session.Stage.ENGINEER
		var role := set_state.actor()
		if not bell_rooms.has(role):
			room = Room.new()
			add_child(room)
			room.setup(set_state,$Vesper.body.finish)
			if room.nameplate: room.nameplate.hide()
			room.face_target = end
			bell_rooms[role] = room
		else:
			room = bell_rooms[role]
			room.process_mode = Node.PROCESS_MODE_PAUSABLE
			room.show()
		if scene=="before_booth" and bell.run.has("open_booth"): room.open_door()
		if room.slip: room.reveal_spool(scene=="mara" and bell.run.has("inspect_tag"),true)
		if scene in ["walk","lists","pay"]:
			player.global_position = Vector3(0,0.02,3.8)
			player.figure.visible = true
			if scene!="walk":
				_bell_view(scene,instant)
				return
		else:
			if not bell_people.has(role):
				_bell_person(set_state)
				bell_people[role] = bell_figure
			else:
				bell_figure = bell_people[role]
				bell_figure.show()
	else:
		return
	opening.near = 0.045
	# Loading runs while the gameplay tree is paused. A paused tween never
	# moves the camera into the set, so prime its actual view synchronously.
	if instant:
		var loading := not bell.visible
		opening.position = start if loading else end
		opening.look_at(Vector3(0,1.1,3.72) if loading else target)
		opening.fov = 72
		if bell_figure: bell_figure.visible = loading
		else: player.figure.visible = loading
		return
	bell_move = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	bell_move.tween_method(func(t: float) -> void:
		var guide := Vector3(shoulder*0.65,eye_level+0.085,3.16)
		opening.position = start.bezier_interpolate(Vector3(shoulder*0.98,eye_level+0.18,4.1),guide,end,t)
		var glance := Vector3(-shoulder*0.24,1.18,3.05)
		var look := glance.lerp(target,smoothstep(0.12,0.9,t))
		opening.look_at(look)
		opening.fov = lerpf(61,72,smoothstep(0.12,0.94,t))
		if bell_figure:
			bell_figure.attentive = t>0.37
			bell_figure.aim = target
			bell_figure.visible = t<0.69
		else:
			player.figure.visible = t<0.69
			player.figure.animate(0.0,get_process_delta_time())
		,0.0,1.0,2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _bell_person(set_state: Session) -> void:
	bell_figure = Staff.new()
	room.add_child(bell_figure)
	bell_figure.setup(CAST[set_state.actor()],eye_level+0.13)
	bell_figure.position = Vector3(0,0.02,3.8)
	bell_figure.rotation.y = PI
	bell_figure.aim = Vector3(0,1.4,0)
	bell_figure.attentive = true

var waypoint := ""
var spots := {"shift":Vector3(-2.65,0,2.7),"index":Vector3(2.65,0,2.7),"desk":Vector3(0.05,0,-0.7),
	"inspect_tag":Vector3(-0.9,0,-0.85),"ask_leon":Vector3(0.88,0,-0.98),
	"inspect_rights":Vector3(2.75,0,2.7),"ask_inez":Vector3(0.18,0,-1.1),
	"open_booth":Vector3(-0.46,0,-2.62),"start_deck":Vector3(-0.22,0,-4.65),
	"inspect_case":Vector3(-2.72,0,2.7),"inspect_booking":Vector3(0,0,-1.23)}
var near_action := ""
var angle := 0.0

func _inspect(id: String) -> void:
	if not room or not bell.walking or not spots.has(id): return
	if near_action==id:
		_finish_reach(id)
	else:
		waypoint=id

func _physics_process(dt: float) -> void:
	if not bell or get_tree().paused or not bell.walking or not room: return
	if bell_move and bell_move.is_running(): return
	var move := Input.get_vector("left","right","forward","back")
	var turn := Input.get_axis("ui_left","ui_right")
	if move.length()>0.01 or absf(turn)>0:
		waypoint = ""
		angle -= turn*dt*1.85
	var direction := Vector3(move.x,0,move.y).rotated(Vector3.UP,angle)
	if waypoint!="":
		var dest: Vector3 = spots[waypoint]
		direction = (dest-player.position)*Vector3(1,0,1)
		if direction.length()<0.25:
			var taken := waypoint
			waypoint = ""
			if taken=="inspect_tag": sound.cue("deck")
			if taken=="open_booth": sound.cue("door")
			_finish_reach(taken)
			return
		direction = direction.normalized()
		angle = lerp_angle(angle,atan2(-direction.x,-direction.z),minf(dt*6,1))
	player.velocity = player.velocity.move_toward(direction*2.5,dt*13)
	player.velocity.y = -0.5
	player.move_and_slide()
	var speed := Vector2(player.velocity.x,player.velocity.z).length()
	stride += speed*dt*4.35
	lean = lerpf(lean,0.0 if bell.reduced else speed*0.004,1.0-exp(-dt*8.0))
	opening.position = player.position+Vector3.UP*(eye_level+lean*sin(stride*2.0))
	# Stay on the evidence through its reaction line. Release the gaze on input.
	var pitch := opening.rotation.x
	if waypoint!="" or move.length()>0.01 or absf(turn)>0:
		pitch = lerpf(pitch,-0.13,1.0-exp(-dt*6.0))
	opening.rotation = Vector3(pitch,angle,lean*0.33*sin(stride))
	room.face_target = opening.position
	near_action = ""
	var actions: Dictionary = bell.run.checks()
	if actions.is_empty(): actions = bell.run.choices
	for id: String in actions:
		if spots.has(id) and player.position.distance_to(spots[id])<1.45:
			near_action=id
	var prompt := "WASD   Walk     Arrows   Turn     Choose a destination to approach it"
	if near_action!="":
		prompt = "E     "+str(actions[near_action] if actions[near_action] is String else actions[near_action][0])
		if Input.is_action_just_pressed("interact"):
			_finish_reach(near_action)
			return
	bell.note.text = prompt

func _finish_reach(id: String) -> void:
	waypoint = ""
	player.velocity = Vector3.ZERO
	var targets := {"ask_leon":Vector3(0.86,1.32,-2.13),"ask_inez":Vector3(0.86,1.29,-2.13),
		"inspect_tag":Vector3(-0.91,0.97,-1.94),"inspect_rights":Vector3(3.76,1.35,1.7),
		"open_booth":Vector3(0,1.26,-3.65),"start_deck":Vector3(0,1.17,-5.95),
		"inspect_case":Vector3(-3.33,0.54,1.94),"inspect_booking":Vector3(0,1.4,-2.4)}
	if not targets.has(id):
		bell.resolve(id)
		return
	if id=="inspect_tag": room.reveal_spool(true,bell.reduced)
	var target: Vector3 = targets[id]
	var aim := opening.global_transform.looking_at(target)
	angle = aim.basis.get_euler().y
	room.face_target = opening.position
	bell_move = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	bell_move.tween_property(opening,"global_transform",aim,0.01 if bell.reduced else 0.42).set_trans(Tween.TRANS_SINE)
	bell_move.tween_callback(bell.resolve.bind(id))
