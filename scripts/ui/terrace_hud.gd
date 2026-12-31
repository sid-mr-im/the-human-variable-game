extends Control

const UI := preload("res://scripts/ui/style.gd")
var stamp: Label
var message: PanelContainer
var controls: Label
var marker: PanelContainer
var tag: Label
var speaker: Label
var warning: Label
var demonstrated := -1.0
var moved := false
var looked := false


func _ready() -> void:
	stamp = UI.label(self,"",20,UI.AMBER)
	stamp.position = Vector2(56,50)
	stamp.hide()
	message = UI.plate(self,Color("101921e3"),26,18)
	var inbox := UI.stack(message,5)
	UI.label(inbox,"UNKNOWN SENDER",18,UI.MINT)
	UI.label(inbox,"They’re ready. Are you?",28)
	UI.label(inbox,"Archive transfer   /   Last cart 18:46",21,UI.DIM)
	var strip := UI.plate(self,Color("101921ce"),23,12)
	controls = UI.label(strip,"",21)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker = UI.plate(self,UI.GLASS,19,10)
	var speech := UI.stack(marker,5)
	speaker = UI.label(speech,"",20,UI.AMBER)
	speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speaker.hide()
	tag = UI.label(speech,"E     Open archive relay",22,UI.MINT)


func _fade(panel: Control, alpha: float) -> void:
	panel.modulate.a = alpha
	panel.visible = alpha > 0.005


func update_view(intro: bool, elapsed: float, captured: bool, near: bool,
		camera: Camera3D, target: Vector3, time: String) -> void:
	speaker.hide()
	tag.add_theme_color_override("font_color",UI.MINT)
	stamp.text = "Meridian Terrace    ·    "+time
	stamp.visible = not intro and time!="18:42"
	tag.text = "E     Open archive relay"
	tag.add_theme_font_size_override("font_size",22)
	marker.reset_size()
	message.position = Vector2(size.x-message.size.x-64,58)
	var arrival := smoothstep(3.46,4.18,elapsed)*(1.0-smoothstep(8.4,9.7,elapsed))
	_fade(message,arrival if time=="18:42" else 0.0)
	marker.visible = near and captured and not intro
	marker.position = Vector2((size.x-marker.size.x)*0.5,size.y-marker.size.y-91)
	var strip := controls.get_parent() as PanelContainer
	var hint := ""
	var opacity := 1.0
	if not captured:
		hint = "Click to resume"
	elif intro:
		hint = "Space     Skip"
	elif not near:
		moved = moved or Input.get_vector("left","right","forward","back").length_squared()>0
		if moved and looked and demonstrated<0.0:
			demonstrated = elapsed
		var demo_end := minf(15.0,demonstrated+1.1 if demonstrated>=0.0 else 15.0)
		opacity = 1.0-smoothstep(demo_end,demo_end+1.0,elapsed)
		hint = "ELIAS VENN    ·    Meridian Terrace    ·    Reach the relay and send Nia a lead.\nW A S D   Move       Mouse   Look       Shift   Run       E   Use relay       Esc   Cursor"
		if elapsed > 25.0 and not near:
			opacity = 1.0
			hint = "Archive relay    /    %d m    ·    %s" % [roundi(camera.global_position.distance_to(target)), "Turn around" if camera.is_position_behind(target) else "Follow the amber marker"]
			if not camera.is_position_behind(target):
				tag.text = "RELAY"
				marker.reset_size()
				marker.position = camera.unproject_position(target).clamp(Vector2.ZERO,size-marker.size)
				marker.show()
		if camera.is_position_behind(target) and elapsed<14 and not moved:
			hint = "Find the relay facing the broadcast tower"
	controls.text = hint
	strip.reset_size()
	strip.position = Vector2((size.x-strip.size.x)*0.5,size.y-strip.size.y-38)
	_fade(strip,opacity if not hint.is_empty() else 0.0)


func subtitle(line: String) -> void:
	stamp.hide()
	message.hide()
	marker.hide()
	controls.text = "Space   Skip"
	var strip := controls.get_parent() as PanelContainer
	strip.modulate.a = 1
	strip.show()
	strip.reset_size()
	strip.position = Vector2((size.x-strip.size.x)/2,size.y-78)
	var spoken := line.contains("“")
	speaker.visible = spoken
	speaker.text = line.get_slice("“",0).strip_edges().to_upper()
	speaker.add_theme_color_override("font_color",UI.MINT if line.contains("Thought") else UI.AMBER)
	tag.text = line.get_slice("“",1).trim_suffix("”") if spoken and line.count("“")==1 else line
	if line.count("“") > 1:
		speaker.hide()
	tag.add_theme_color_override("font_color",UI.PAPER)
	tag.add_theme_font_size_override("font_size",28)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker.show()
	marker.reset_size()
	marker.position = Vector2((size.x-marker.size.x)/2,size.y-marker.size.y-116)


func indoor(prompt: String, captured: bool, mara: bool, counsel: bool) -> void:
	stamp.hide()
	message.hide()
	speaker.hide()
	tag.add_theme_color_override("font_color",UI.MINT)
	tag.text = prompt
	tag.add_theme_font_size_override("font_size",22)
	marker.reset_size()
	marker.show()
	marker.position = Vector2((size.x-marker.size.x)/2,size.y-marker.size.y-90)
	var strip := controls.get_parent() as PanelContainer
	strip.modulate.a = 1
	strip.show()
	var location := "MARA   /   TRANSFER ROOM" if mara else ("ADRIAN   /   LEGAL RECORDS" if counsel else "NIA   /   PRESS GALLERY")
	controls.text = location + "    /    W A S D   Move     E   Interact     Esc   Cursor" if captured else "Click to resume"
	strip.reset_size()
	strip.position = Vector2((size.x-strip.size.x)/2,size.y-78)


func storage_warning() -> void:
	if warning:
		return
	var plate := UI.plate(get_parent(),UI.GLASS)
	plate.position = Vector2(24,24)
	warning = UI.label(plate,"Save failed. Progress lasts only in this tab.",22,UI.AMBER)
