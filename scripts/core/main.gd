extends Node3D

const World := preload("res://scripts/world/vesper.gd")
const Session := preload("res://scripts/architect/archive_operation.gd")
const Relay := preload("res://scripts/ui/relay.gd")
const INTRO_SECONDS := 5.2
const REACH := 2.05
enum Mode { OPENING, WALK, RELAY }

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
			return
		if inspect_web: _report_web()
		if mode != Mode.RELAY:
			captured = JavaScriptBridge.eval("document.pointerLockElement===document.querySelector('canvas')",true)
			player.enabled = captured and mode == Mode.WALK
	elapsed += delta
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
		JavaScriptBridge.eval("window.inRelay="+str(mode == Mode.RELAY),true)
		if not active:
			JavaScriptBridge.eval("if(document.pointerLockElement) document.exitPointerLock()",true)
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if active else Input.MOUSE_MODE_VISIBLE
	player.enabled = active and mode == Mode.WALK


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		_capture(false)


func can_interact() -> bool:
	return mode == Mode.WALK and captured and player.position.distance_to(World.RELAY) <= REACH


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
	elif mode == Mode.OPENING:
		if event.is_action_pressed("skip"):
			finish_opening()
	elif captured:
		if event is InputEventMouseMotion:
			player.look(event.screen_relative)
			hud.looked = hud.looked or event.screen_relative.length_squared() > 1.0
		elif event.is_action_pressed("interact") and can_interact():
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
	_capture(true)


func _replay() -> void:
	if operation.stage == Session.Stage.RESOLVED:
		operation = Session.new()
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
	var info := {"mode":mode,"z":player.position.z,"stage":operation.stage,
		"fps":Engine.get_frames_per_second(),"frame":Engine.get_frames_drawn(),"captured":captured,"near":can_interact(),"speed":player.velocity.length(),"buttons":buttons}
	JavaScriptBridge.eval("window.thv="+JSON.stringify(info),true)
