extends Control
const Field := preload("res://scripts/architect/field.gd")
const Film := preload("res://scripts/ui/field_film.gd")
const Interior := preload("res://scripts/world/field_room.gd")
var game
var sound: Node
var run := Field.new()
var saved: RefCounted
var replay := false
var reduced := false
var manual := false
var walking := false # Legacy waypoint controller stays parked.
var qa := false
var subtitle := Label.new()
var source := Label.new()
var location := Label.new()
var prompt := Label.new()
var notes := Label.new()
var art := TextureRect.new()
var curtain := ColorRect.new()
var strip := ColorRect.new()
var rooms := {}
var interior: StaticBody3D
var film: Array = []
var index := 0
var hold := 0.0
var skip := 0.0
var yaw := 0.0
var pitch := -0.16
var nearby := ""
var warning := ""
var last_hit := -1000
var chapters := false
var page := 0
var inspecting := false

func _label(label: Label, top: float, bottom: float, font: int, color: String) -> void:
	add_child(label)
	label.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	label.anchor_top = top
	label.anchor_bottom = bottom
	label.offset_left = 70
	label.offset_right = -70
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",font)
	label.add_theme_color_override("font_color",Color(color))
	label.add_theme_color_override("font_shadow_color",Color.BLACK)
	label.add_theme_constant_override("shadow_offset_y",2)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _ready() -> void:
	game = get_parent().get_parent()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	for item: Control in [curtain,art,strip]:
		add_child(item)
		item.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	curtain.color = Color("080d12")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	strip.color = Color("071019e9")
	strip.anchor_top = 0.76
	_label(location,0.01,0.08,26,"ffdc9e")
	_label(source,0.768,0.818,25,"edbd7d")
	_label(subtitle,0.815,0.951,34,"fff6ea")
	_label(prompt,0.95,1,24,"b1e0dd")
	_label(notes,0.06,0.93,30,"fff4de")
	notes.hide()
	qa = JavaScriptBridge.eval("location.search==='?qa'",true)

func apply_quality() -> void:
	get_viewport().scaling_3d_scale = 0.75 if JavaScriptBridge.eval("document.getElementById('economy').checked",true) else 1.0

func load_slot() -> void:
	var slot := -1
	for i in 2:
		var raw: String = JavaScriptBridge.eval("loadCampaign(%d)"%i,true)
		if raw=="": continue
		saved = Field.restore(raw)
		if saved:
			slot = i
			if i: warning = "Recovered the previous checkpoint."
			break
		warning = "Damaged save. No valid checkpoint."
	JavaScriptBridge.eval("menuReady(%d,%s,%s,true)"%[slot,str(slot>=0),JSON.stringify(warning)],true)

func _save() -> void:
	if replay: return
	if not JavaScriptBridge.eval("saveCampaign("+JSON.stringify(run.encode())+")",true):
		warning = "   ·   Unsaved, tab only"

func launch(action: String) -> void:
	manual = JavaScriptBridge.eval("holdLines.checked",true)
	reduced = JavaScriptBridge.eval("motion.checked",true)
	apply_quality()
	subtitle.add_theme_font_size_override("font_size",40 if JavaScriptBridge.eval("document.querySelector('#large').checked",true) else 34)
	if action=="resume":
		_cursor(not film.is_empty() or notes.visible or chapters)
		return
	show()
	run = Field.new()
	replay = action=="replay"
	if replay:
		chapters = true
		curtain.show()
		art.hide()
		strip.hide()
		notes.show()
		notes.text = "CHAPTER REPLAY     •     Original checkpoint protected\n\n0     Historical prologue"
		for i in range(1,Field.AREAS[saved.area][3]+1):
			notes.text += "\n%d     %s"%[i,Field.CHAPTERS[i]]
		return
	if action=="continue" and saved:
		run = saved
		_enter(true)
	else:
		_play(Film.HISTORY)

func _cursor(menu: bool) -> void:
	JavaScriptBridge.eval("window.inRelay="+str(menu)+";if(window.inRelay && document.pointerLockElement)document.exitPointerLock()",true)

func _play(sequence: Array) -> void:
	_cursor(true)
	curtain.show()
	strip.show()
	film = sequence
	index = -1
	_next()

func _next() -> void:
	index += 1
	if index>=film.size():
		if run.area=="end":
			index = film.size()-1
			hold = INF
			prompt.text = "End of Part I    ·    Reload for chapter replay"
			return
		film = []
		_save()
		_enter(false)
		return
	var frame: Array = film[index]
	art.visible = frame[0]>=0
	if art.visible: art.texture = Film.panel(frame[0])
	location.text = frame[1]
	_say(frame[2]+"|"+frame[3])
	if frame.size()>4: sound.cue(frame[4])
	prompt.text = "Space    Advance" + ("      Hold K    Skip history" if run.area!="end" else "")

func _say(message: String) -> void:
	source.text = message.get_slice("|",0).to_upper()
	subtitle.text = message.get_slice("|",1)
	strip.show()
	hold = Film.seconds(subtitle.text)

func _heading() -> void:
	var meta: Array = Field.AREAS[run.area]
	location.text = "%s    /    %s      %s    ·    %s"%[meta[0],meta[1],run.clock,Field.CHAPTERS[meta[3]]]+warning+("   ·   Replay" if replay else "")

func _enter(instant: bool) -> void:
	nearby = ""
	_heading()
	prompt.text = ""
	yaw = 0.0
	inspecting = false
	pitch = -0.16
	if interior:
		interior.hide()
		interior.process_mode = PROCESS_MODE_DISABLED
		interior = null
	game.get_node("Vesper").body.process_mode = PROCESS_MODE_DISABLED
	if run.area=="end":
		game.get_node("Vesper").hide()
		_play(_ending())
		return
	curtain.hide()
	art.hide()
	notes.hide()
	_cursor(false)
	var set_id: String = {"cart":"mara","press":"press","law":"adrian","floor":"walk"}.get(run.area,"")
	game._bell_view(set_id,true)
	if game.room: game.room.dress_for(run,reduced or instant)
	game.player.global_position = Vector3(0,0.02,3.8)
	game.player.velocity = Vector3.ZERO
	game.player.figure.rotation.y = 0
	if set_id=="":
		if run.area=="roof":
			var city = game.get_node("Vesper")
			city.show()
			city.body.process_mode = PROCESS_MODE_PAUSABLE
			city.evening(1.0)
			city.environment.sky.sky_material.set_shader_parameter("night",1.0)
			city.sunlight.light_energy = 0.26
		if not rooms.has(run.area):
			var room := Interior.new()
			game.add_child(room)
			room.build(run,game.get_node("Vesper").body.finish)
			rooms[run.area] = room
		interior = rooms[run.area]
		interior.process_mode = PROCESS_MODE_PAUSABLE
		interior.show()
		game.eye_level = 1.53
	_take_control(instant or reduced)
	sound.change(0 if run.area in ["home","roof"] else 1)
	_say(run.arrival)
	if run.area=="home": sound.cue("phone")
	_sync_room()

func _sync_room() -> void:
	if run.area=="cart": game.room.reveal_spool(run.has("inspect_tag"),true)
	if run.area=="press" and run.has("open_booth"): game.room.open_door()

func _ending() -> Array:
	var blow := "Ruth catches his sleeve. The alarm draws a guard, but Saye wrenches her hand away." if run.has("warn") else "The lights go. Ruth pulls the release. Saye drives him against the rail."
	var clerk := "The clerk struck my attachment. Adrian beat me." if run.has("strike") else ("Three signatures got the file to the examiner." if run.has("joint") else "Nobody filed the joint objection. All I have is what went out live.")
	var file := "I photographed the inventory." if run.has("presscopy") else "I put the slip under Mara’s label."
	if run.has("reserve"): file = "I left the union an independent copy."
	var trail := "The union can still file its own copy." if run.has("reserve") else "There isn’t a second filing."
	return [
		[7,"23:56    •    Service landing","Mara Vale","You made a timetable of us. You even knew which train Leon would run for."],
		[13,"Inside the tower","Corin Saye","He’s got a second feed. If he gets to that switch, every address is public. Put him over the rail."],
		[13,"Inside the tower","Ruth Calder","My boy’s behind one of those doors. I won’t wait to see if he’s bluffing."],
		[8,"Adrian    ·    telephone","Adrian Holt","I’ll put him in a courtroom myself. Ruth, don’t touch him.","phone"],
		[14,"23:58    •    At the rail","Nia Reyes","You put me on a schedule. How much time did I get to miss my father?"],
		[14,"At the rail","Elias Venn","I thought if you heard him, just once…"],
		[14,"At the rail","Nia Reyes","Finish the sentence. What was I supposed to do for you?"],
		[14,"The landing alarm" if run.has("warn") else "Power cut","Landing microphone",blow,"door"],
		[15,"23:59","Nia Reyes","Elias! Give me your hand!"],
		[-1,"","Harbour below","[A single impact. Water against steel.]"],
		[7,"00:01    •    Searchlights","Mara","They’ve brought his coat up. Nia, you can let go now."],
		[5,"00:02    •    Studio return","Nia","When Dad died I kept calling his number to hear him say his name. I just dialled Elias."],
		[5,"Police statement","Producer",("We recorded the order. Saye can’t call this a fall." if run.has("record") else "The line was private. They need your statement.")+(" Your warning’s in the alarm log." if run.has("warn") else " They found your prints on the cutoff.")],
		[2,"Morning edition","Editor",("Your father is cleared. The guarantee renews at six." if run.has("deal") else run.broadcast_result())],
		[-1,"THE HUMAN VARIABLE    /    PART I","The Second Bell","Created by Siddhant Sarthak\nOriginal illustrations and music · OpenAI tools"],
		[-1,"CREDITS","Made with Godot","Characters · Mint    /    Animation · Quaternius\nFull asset credits and licences in the main menu."],
		[11,"00:06    •    Lower service landing","Elias Venn   ·   thought","My left hand won’t close. I thought Ruth would hesitate. I was wrong."],
		[4,"Under the label    •    Earlier tonight","Elias Venn   ·   thought",file+" I couldn’t get them to stand together against Saye. I could get them to stand together against me."],
		[12,"Winter minutes    •    Joint objection clause","Elias Venn   ·   thought",clerk+" "+trail],
		[11,"Lower landing    •    A carbon copy inside his cuff","Elias Venn   ·   thought","The spanner’s still here. My copy says first ferry. Someone changed the original to eleven fifty. Ten minutes before I fell."],
		[11,"Incoming message    •    The sender’s initials match","Unknown","You were supposed to die.","phone"],
		[-1,"","","THE HUMAN VARIABLE WILL RETURN."]
	]

func _input(event: InputEvent) -> void:
	if not visible or get_tree().paused: return
	if event is InputEventMouseMotion and not curtain.visible and not _moving_camera():
		if JavaScriptBridge.eval("!!document.pointerLockElement",true):
			yaw -= event.relative.x*0.0026
			pitch = clampf(pitch-event.relative.y*0.002,-0.93,0.45)
	if not event is InputEventKey or not event.pressed or event.echo: return
	var key: int = event.keycode
	if chapters:
		var chapter: int = key-KEY_0
		if chapter<0 or chapter>Field.AREAS[saved.area][3]: return
		chapters = false
		notes.hide()
		if chapter==0: _play(Film.HISTORY)
		else:
			for id: String in saved.logbook:
				if Field.AREAS[run.area][3]>=chapter: break
				run.commit(id)
			_enter(true)
		return
	if key==KEY_SPACE:
		if not film.is_empty(): _next()
		elif not notes.visible: hold = 0
		return
	if not film.is_empty() or _moving_camera(): return
	if key==KEY_N:
		notes.visible = not notes.visible
		curtain.visible = notes.visible
		_cursor(notes.visible)
		if notes.visible:
			page = 0
			_notebook()
		return
	if notes.visible:
		if key in [KEY_LEFT,KEY_RIGHT]:
			page = maxi(0,page+(1 if key==KEY_LEFT else -1))
			_notebook()
		return
	if key==KEY_E and Time.get_ticks_msec()-last_hit>270:
		last_hit = Time.get_ticks_msec()
		_interact()

func _moving_camera() -> bool:
	return game.bell_move!=null and game.bell_move.is_running()

func _notebook() -> void:
	var known: Array = run.receipts.get(run.actor(),[])
	page = mini(page,maxi(0,(known.size()-1)/3))
	notes.text = run.actor()+"    /    Field notes     •     ← Older     Newer →     N to close\n\n"
	var end := known.size()-page*3
	for item: Array in known.slice(maxi(0,end-3),end):
		notes.text += item[0]+"\n"+item[1].get_slice("|",1)+"\n\n"
	if known.is_empty(): notes.text += run.arrival.get_slice("|",1)

func _interact() -> void:
	if nearby=="" or not run.sites.has(nearby): return
	var id := nearby
	var site: Dictionary = run.sites[id]
	if game.player.position.distance_to(site.at)>1.92: return
	if not run.allowed(id) and not run.has(id):
		_say(site.why)
		return
	var old := run.area
	if run.commit(id): _save()
	if old!=run.area:
		sound.cue("door")
		_enter(false)
	else:
		_heading()
		_say(run.line)
		if id in ["phone","nia","offer","protect","ruth","engineer","witness"]: sound.cue("phone")
		if id=="inspect_tag": game.room.reveal_spool(true,reduced)
		if id not in ["open_booth","depart"]:
			var focus: Vector3 = site.at-game.player.position
			if Vector2(focus.x,focus.z).length()>0.42:
				inspect_yaw = yaw+angle_difference(yaw,atan2(-focus.x,-focus.z))
			else:
				inspect_yaw = yaw
			inspect_pitch = -0.12 if id in ["inez","ask_leon"] else -0.48
			inspecting = true
			var start := Vector2(yaw,pitch)
			game.bell_move = game.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
			game.bell_move.tween_method(func(t: float) -> void:
				yaw = lerpf(start.x,inspect_yaw,t)
				pitch = lerpf(start.y,inspect_pitch,t)
				_zoom = t
				,0.0,1.0,0.01 if reduced else 0.34).set_trans(Tween.TRANS_SINE)
		if id=="open_booth": game.room.open_door()
		if id=="listen":
			game.room.playback = true
			sound.cue("deck")

func _process(delta: float) -> void:
	if not visible: return
	if qa: _report()
	if notes.visible: return
	if not manual and not _moving_camera(): hold -= delta
	if not film.is_empty():
		skip = skip+delta if Input.is_key_pressed(KEY_K) else 0.0
		if skip>0.65 and run.area!="end":
			index = film.size()
			_next()
		elif hold<=0: _next()
	elif hold<=0:
		subtitle.text = ""
		source.text = ""
		strip.hide()

const Staff := preload("res://scripts/player/staff.gd")
var subject: Node3D
var _travel := 1.0
var _zoom := 0.0
var inspect_yaw := 0.0
var inspect_pitch := 0.0
var probe := SphereShape3D.new()
var reach := 1.0

func _take_control(instant: bool) -> void:
	var role := run.actor().to_lower()
	game.eye_level = {"elias":1.67,"mara":1.61,"nia":1.52,"adrian":1.69}[role]
	if game.bell_move: game.bell_move.kill()
	for other: Staff in game.bell_people.values(): other.hide()
	game.player.figure.visible = role=="elias"
	subject = game.player.figure if role=="elias" else game.bell_people[role]
	if subject is Staff:
		subject.position = game.player.position
		subject.rotation.y = PI
		subject.stride = 0.0
		subject.attentive = false
	subject.show()
	nearby = ""
	probe.radius = 0.13
	reach = 1.0
	_zoom = 0.0
	_travel = 1.0 if instant else 0.0
	# Menu actions can arrive after physics but before the first visible frame.
	# All rooms reserve the same clear spawn bay. Sweep once physics resumes.
	_follow(0.0,true)
	if not instant:
		game.bell_move = game.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
		game.bell_move.tween_property(self,"_travel",1.0,1.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _sweep(origin: Vector3, offset: Vector3) -> float:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = probe
	query.transform = Transform3D(Basis.IDENTITY,origin)
	query.motion = offset
	query.collision_mask = 1
	query.exclude = [game.player.get_rid()]
	var space: PhysicsDirectSpaceState3D = game.player.get_world_3d().direct_space_state
	return space.cast_motion(query)[0]

func _follow(dt: float, spawning := false) -> void:
	var cam: Camera3D = game.opening
	var eye: Vector3 = game.player.position+Vector3.UP*game.eye_level
	var view := Basis.from_euler(Vector3(pitch,yaw,0))
	var offset := view*Vector3(0.58,0.31,2.68-_zoom*0.92)
	offset = Vector3(1.94,0.53,0.92).lerp(offset,_travel)
	var safe := 1.0 if spawning else _sweep(eye,offset)
	reach = minf(safe,lerpf(reach,1.0,1.0-exp(-dt*7)))
	var boom := offset*reach
	# Rise over the near shoulder when a wall leaves no trailing space.
	var tight := 1.0-smoothstep(0.42,1.15,boom.length())
	if tight>0:
		boom += Vector3.UP*tight*0.88
		boom *= _sweep(eye,boom)
		var lateral := view.x*tight*1.22
		var slide := _sweep(eye+boom,lateral)
		var adjusted := boom+lateral*slide
		if _sweep(eye,adjusted)>=0.999: boom = adjusted
	cam.position = eye+boom
	var aim := eye+view*Vector3(0.58,-0.18,-2.2)
	var close := eye-Vector3.UP*0.38-view.z*0.46
	cam.look_at((eye-Vector3.UP*0.34).lerp(aim,_travel).lerp(close,tight))
	cam.fov = lerpf(58.0,70.0,_travel)-_zoom*7.0

func _physics_process(dt: float) -> void:
	if not visible or curtain.visible or not subject: return
	if _moving_camera():
		_follow(dt)
		return
	var player: CharacterBody3D = game.player
	var move := Input.get_vector("left","right","forward","back")
	yaw -= Input.get_axis("ui_left","ui_right")*dt*1.9
	pitch = clampf(pitch+Input.get_axis("ui_down","ui_up")*dt,-0.93,0.45)
	if inspecting and move.length()>0:
		_zoom = move_toward(_zoom,0.0,dt*5)
		pitch = lerpf(pitch,-0.16,1.0-exp(-dt*9))
		if _zoom==0 and absf(pitch+0.16)<0.02: inspecting = false
	var direction := Vector3(move.x,0,move.y).rotated(Vector3.UP,yaw)
	var pace := 4.4 if Input.is_key_pressed(KEY_SHIFT) else 2.45
	player.velocity = player.velocity.move_toward(direction*pace,dt*12)
	player.velocity.y = -0.55
	player.move_and_slide()
	var eye: Vector3 = player.position+Vector3.UP*game.eye_level
	var speed := Vector2(player.get_real_velocity().x,player.get_real_velocity().z).length()
	if direction.length()>0.05:
		var facing := atan2(-direction.x,-direction.z)+(PI if subject is Staff else 0.0)
		subject.rotation.y = rotate_toward(subject.rotation.y,facing,dt*8)
	if subject is Staff:
		subject.position = player.position
		subject.stride = move_toward(subject.stride,minf(1.35,speed/2.45),dt*7)
		subject.foot_phase = fposmod(subject.foot_phase+speed*dt*TAU/1.68,TAU)
		subject.attentive = inspecting
		subject.aim = eye+Vector3.FORWARD.rotated(Vector3.UP,yaw)*2
	else:
		game.player.figure.animate(speed,dt)
	_follow(dt)
	if game.room: game.room.face_target = eye
	if interior: interior.attend(eye,dt)
	nearby = ""
	var distance := 1.77
	for id: String in run.sites:
		var d: float = player.position.distance_to(run.sites[id].at)
		if id=="open_booth" and run.has(id): continue
		if id=="depart" and player.position.z<4.25: continue
		if d<distance:
			nearby = id
			distance = d
	prompt.text = "WASD    Move     •     Arrows    Look     •     N    Notes" if nearby=="" else "E     "+run.sites[nearby].title
	if hold>0 and manual: prompt.text += "     •     Space    Clear subtitle"

func _report() -> void:
	var p: Vector3 = game.player.position
	var state := [run.area,index,film.size(),p.x,p.z,nearby,run.logbook.size(),_moving_camera(),run.actor(),notes.visible,yaw,pitch,subject!=null and subject.is_visible_in_tree(),game.opening.position.distance_to(game.player.position+Vector3.UP*game.eye_level)]
	JavaScriptBridge.eval("window.fieldQA="+JSON.stringify(state),true)
