extends Control
const Bell := preload("res://scripts/architect/bell.gd")
const SHEETS := [preload("res://assets/bell_history.png"), preload("res://assets/bell_present.png"),preload("res://assets/bell_winter.png"),preload("res://assets/bell_roof.png")]
var run := Bell.new()
var book := preload("res://scripts/ui/notebook.gd").new()
signal explore(id: String)
var walking := false
var saved: Array = []
signal viewpoint(scene: String, instant: bool)
var bg := ColorRect.new()
var art := TextureRect.new()
var banner := Label.new()
var speaker := Label.new()
var text := Label.new()
var status := Label.new()
var options := HBoxContainer.new()
var sound: Node
var replay := false
var reduced := false
var large := false
var motion: Tween
var last := -2
var locked := false
var warning := ""
var note := Label.new()
var qa := false
var manual := false
var seconds_left := -1.0
var performing := false
var spoken_last := false
var generation := 0
var pending_id := ""

func _process(delta: float) -> void:
	if not visible: return
	var talking: bool = sound.spoken!=""
	if talking!=spoken_last:
		JavaScriptBridge.eval("window.duckScore("+str(talking)+")",true)
		spoken_last=talking
	if performing: return
	if not talking and pending_id!="":
		var id := pending_id
		pending_id=""
		act(id)
		return
	if seconds_left<0: return
	seconds_left = maxf(0,seconds_left-delta)
	if seconds_left==0 and sound.spoken=="" and not locked:
		seconds_left = -1
		act(run.choices.keys()[0])

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.color = Color("091218")
	var backing := ColorRect.new()
	add_child(backing)
	backing.color = Color("091016e8")
	var fade := GradientTexture2D.new()
	fade.fill_from = Vector2(0,0)
	fade.fill_to = Vector2(0,1)
	fade.gradient = Gradient.new()
	fade.gradient.colors = PackedColorArray([Color("09101600"),Color("091016e8")])
	var edge := TextureRect.new()
	backing.add_child(edge)
	edge.texture = fade
	edge.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	edge.offset_top = -120
	edge.mouse_filter = MOUSE_FILTER_IGNORE
	backing.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	backing.offset_top = -370
	add_child(art)
	move_child(art,1)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var shade := ColorRect.new()
	add_child(shade)
	shade.z_index = 1
	banner.z_index = 2
	status.z_index = 2
	shade.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	shade.color = Color("0c1118ad")
	shade.offset_bottom = 78
	for label: Label in [banner,status,speaker,text]:
		add_child(label)
		label.add_theme_font_size_override("font_size",24)
		label.add_theme_color_override("font_color",Color("ecbd84"))
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_color_override("font_color",Color("faf4e9"))
	add_child(note)
	note.add_theme_font_size_override("font_size",23)
	note.add_theme_color_override("font_color",Color("9cc8c8"))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(options)
	options.add_theme_constant_override("separation",20)
	add_child(book)
	book.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	book.offset_left = 70
	book.offset_right = -70
	book.offset_top = 100
	book.offset_bottom = -80
	book.z_index = 5
	book.hide()
	book.signed.connect(render)
	resized.connect(layout)
	qa = JavaScriptBridge.eval("location.search==='?qa'",true)
	layout()

func layout() -> void:
	var base := size.y-370
	art.size = Vector2(size.x,maxf(base-78,size.x/1.78))
	art.position.y = 78
	art.z_index = 0
	banner.position = Vector2(64,10)
	banner.size = Vector2(size.x-128,58)
	status.position = Vector2(64,10)
	status.size = banner.size
	speaker.position = Vector2(72,base+17)
	note.position = Vector2(600,base+17)
	note.size = Vector2(size.x-680,34)
	text.position = Vector2(72,base+58)
	text.size = Vector2(size.x-144,149)
	options.position = Vector2(72,size.y-145)
	options.size = Vector2(size.x-144,108)

func load_slot() -> void:
	var slot := -1
	for i in 2:
		var raw: String = JavaScriptBridge.eval("window.loadCampaign(%d)"%i,true)
		if raw.is_empty(): continue
		var candidate := Bell.new()
		if candidate.decode(raw):
			saved = candidate.logbook.duplicate()
			slot = i
			if i: warning = "Recovered the previous checkpoint."
			break
		warning = "Damaged save. No valid checkpoint."
	JavaScriptBridge.eval("window.menuReady(%d,%s,%s,true)"%[slot,str(slot>=0),JSON.stringify(warning)],true)

func apply_quality() -> void:
	var scale_3d := 0.75 if JavaScriptBridge.eval("document.querySelector('#economy').checked",true) else 1.0
	if not is_equal_approx(get_viewport().scaling_3d_scale,scale_3d):
		get_viewport().scaling_3d_scale = scale_3d

func launch(action: String) -> void:
	manual = JavaScriptBridge.eval("holdLines.checked",true)
	apply_quality()
	reduced = JavaScriptBridge.eval("motion.checked",true)
	large = JavaScriptBridge.eval("document.querySelector('#large').checked",true)
	text.add_theme_font_size_override("font_size",40 if large else 34)
	if action=="resume": return
	show()
	replay = action=="replay"
	if replay:
		var session := Bell.new()
		session.restore(saved)
		banner.text = "CHAPTER REPLAY     /     Separate from your campaign"
		for i in session.chapter+1:
			button(Bell.TITLES[i],begin.bind(i))
		return
	begin(-1 if action=="continue" else 0)

func begin(index: int) -> void:
	run = Bell.new()
	run.restore(saved,index)
	render()

func button(title: String, callback: Callable) -> void:
	var b := Button.new()
	b.text = title
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size",(25 if large else 23) if run.choices.size()>=4 else (30 if large else 27))
	for state: String in ["normal","hover","focus","pressed"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color("161d23d9") if state=="normal" else Color("343634")
		box.border_width_bottom = 2
		box.border_color = Color("eab57b") if state!="normal" else Color("52514d")
		box.content_margin_left = 20
		box.content_margin_right = 20
		b.add_theme_stylebox_override(state,box)
	options.add_child(b)
	b.pressed.connect(callback)
	if options.get_child_count()==1: b.grab_focus()

func act(id: String) -> void:
	if locked or book.visible or performing: return
	if sound.spoken!="":
		pending_id=id
		return
	if walking:
		explore.emit(id)
		return
	resolve(id)

func resolve(id: String) -> void:
	if not run.play(id): return
	render()

func render() -> void:
	generation+=1
	var own := generation
	pending_id=""
	performing=false
	if qa: JavaScriptBridge.eval("window.bellPresenting=true",true)
	for b in options.get_children():
		options.remove_child(b)
		b.queue_free()
	locked = true
	get_tree().create_timer(0.23).timeout.connect(func() -> void: locked=false)
	if not replay:
		var ok: bool = JavaScriptBridge.eval("window.saveCampaign(%s)"%JSON.stringify(run.encode()),true)
		warning = "" if ok else "Unsaved • tab only"
	banner.text = run.place
	status.text = ("REPLAY    " if replay else "")+warning+"    "+run.actor.to_upper()
	speaker.text = run.speaker.to_upper()
	var accent := str({"Mara":"f1c482","Nia":"f39f80","Adrian":"b3c7de"}.get(run.actor,"e1cda8"))
	speaker.add_theme_color_override("font_color",Color(accent))
	status.add_theme_color_override("font_color",Color(accent))
	note.text = run.plan_label()
	text.text = run.line
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if run.picture<0 else HORIZONTAL_ALIGNMENT_LEFT
	if run.picture<0:
		speaker.position.y = size.y*0.33
		text.position.y = size.y*0.42
	else:
		layout()
	walking = run.scene=="walk" or not run.checks().is_empty()
	var room_view := run.scene in ["before_booth","mara","press","adrian","walk","lists","pay"]
	bg.visible = not room_view
	viewpoint.emit(run.scene,reduced)
	if last != run.picture:
		last = run.picture
		art.visible = last>=0
		if last>=0:
			var atlas := AtlasTexture.new()
			atlas.atlas = SHEETS[last/4]
			var half := atlas.atlas.get_size()/2
			atlas.region = Rect2(Vector2(last%2,(last%4)/2)*half+Vector2.ONE*5,half-Vector2.ONE*10)
			art.texture = atlas
			art.pivot_offset = Vector2(art.size.x/2,0)
			art.scale = Vector2.ONE
			art.modulate.a = 1.0
			if motion: motion.kill()
			if not reduced:
				art.modulate.a = 0.4
				motion = create_tween().set_parallel()
				motion.tween_property(art,"modulate:a",1.0,0.5)
	art.visible = not room_view and last>=0
	if not run.checks().is_empty():
		var heard := run.inspection_text()
		speaker.text = heard[0].to_upper()
		text.text = heard[1]
	if run.checks().is_empty() and not run.prelude().is_empty():
		performing=true
		var body := text.text
		var nameplate := speaker.text
		seconds_left=-1
		for beat: Array in run.prelude():
			if not performing: break
			speaker.text = str(beat[0]).to_upper()
			text.text = beat[1]
			sound.speak("“"+text.text+"”")
			note.text="Space   ·   Skip exchange"
			var remaining := maxf(1.7,text.text.split(" ").size()*0.32)
			while performing and (manual or remaining>0 or sound.spoken!=""):
				await get_tree().process_frame
				if generation!=own: return
				if not get_tree().paused: remaining-=get_process_delta_time()
		performing=false
		text.text=body
		speaker.text=nameplate
		note.text=run.plan_label()
	sound.speak("“"+text.text+"”")
	sound.change(1 if run.picture in [4,5,6] else 0)
	if run.scene in ["toast","taps"]: sound.cue("deck")
	if run.scene in ["call","last"]: sound.cue("phone")
	if run.scene in ["black","school"]: sound.cue("door")
	seconds_left = -1
	if not run.checks().is_empty():
		for id: String in run.checks(): button(run.checks()[id],act.bind(id))
	elif run.scene=="arrange":
		book.open(run)
	elif run.cinematic() and not manual:
		seconds_left = maxf(3.2,run.line.split(" ").size()*0.36+1.2)
		note.text = "Space   ·   Advance"
	else:
		for id: String in run.choices:
			button(run.choices[id][0],act.bind(id))
	if run.scene in ["material","reserve","condition","fallback"]:
		button("Rework the draft",func() -> void:
			if not locked and run.revise(): render())
	if run.scene=="end":
		button("Main menu",func() -> void: JavaScriptBridge.eval("location.reload()",true))
	if qa:
		var state := [run.scene,run.checks().keys() if not run.checks().is_empty() else run.choices.keys(),run.actor,run.logbook.size()]
		JavaScriptBridge.eval("window.bellPresenting=false;window.bellReading=%d;window.bellQA=%s"%[run.line.split(" ").size(),JSON.stringify(state)],true)
	if run.scene=="credits": sound.cue("deck")

func _unhandled_key_input(event: InputEvent) -> void:
	if book.visible or get_tree().paused or not visible or locked or not event.is_pressed() or event.is_echo(): return
	if event is InputEventKey:
		if performing and event.keycode==KEY_SPACE:
			performing=false
			sound.stop_speech()
			get_viewport().set_input_as_handled()
			return
		if seconds_left>=0 and event.keycode in [KEY_SPACE, KEY_ENTER, KEY_1]:
			act(run.choices.keys()[0])
			get_viewport().set_input_as_handled()
			return
		var index: int = event.keycode-KEY_1
		if index>=0 and index<options.get_child_count():
			options.get_child(index).pressed.emit()


func _gui_input(event: InputEvent) -> void:
	if performing and event is InputEventMouseButton and event.pressed:
		performing=false
		sound.stop_speech()
		return
	if seconds_left>=0 and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		act(run.choices.keys()[0])
		accept_event()
