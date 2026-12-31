extends Control

const UI := preload("res://scripts/ui/style.gd")
var title: PanelContainer
var stamp: Label
var message: PanelContainer
var controls: Label
var marker: PanelContainer
var tag: Label
var demonstrated := -1.0
var moved := false
var looked := false


func _ready() -> void:
	title = UI.plate(self,Color("101921bf"),25,16)
	var place := UI.stack(title,2)
	stamp = UI.label(place,"V E S P E R     /     18:42",19,UI.AMBER)
	UI.label(place,"Meridian Terrace",35)
	message = UI.plate(self,Color("101921e3"),26,18)
	var inbox := UI.stack(message,5)
	UI.label(inbox,"UNKNOWN SENDER",18,UI.MINT)
	UI.label(inbox,"They’re ready. Are you?",28)
	var strip := UI.plate(self,Color("101921ce"),23,12)
	controls = UI.label(strip,"",21)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker = UI.plate(self,UI.GLASS,19,10)
	tag = UI.label(marker,"E     Open archive relay",22,UI.MINT)


func _fade(panel: Control, alpha: float) -> void:
	panel.modulate.a = alpha
	panel.visible = alpha > 0.005


func update_view(intro: bool, elapsed: float, captured: bool, near: bool,
		camera: Camera3D, target: Vector3, time: String) -> void:
	tag.text = "E     Open archive relay"
	tag.add_theme_font_size_override("font_size",22)
	marker.reset_size()
	stamp.text = "V E S P E R     /     " + time
	title.position = Vector2(74,size.y-title.size.y-87+14*(1.0-smoothstep(0,1,elapsed)))
	_fade(title,smoothstep(0.18,1.18,elapsed)*(1-smoothstep(3.1,4.45,elapsed)))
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
		hint = "W A S D   Move       Mouse   Look       Shift   Run       E   Use relay       Esc   Cursor"
		if camera.is_position_behind(target) and elapsed<14 and not moved:
			hint = "Find the relay facing the broadcast tower"
	controls.text = hint
	strip.reset_size()
	strip.position = Vector2((size.x-strip.size.x)*0.5,size.y-strip.size.y-38)
	_fade(strip,opacity if not hint.is_empty() else 0.0)


func subtitle(line: String) -> void:
	title.hide()
	message.hide()
	marker.hide()
	controls.text = "Space   Skip"
	var strip := controls.get_parent() as PanelContainer
	strip.modulate.a = 1
	strip.show()
	strip.reset_size()
	strip.position = Vector2((size.x-strip.size.x)/2,size.y-78)
	tag.text = line
	tag.add_theme_font_size_override("font_size",28)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker.show()
	marker.reset_size()
	marker.position = Vector2((size.x-marker.size.x)/2,size.y-marker.size.y-116)


func indoor(prompt: String, captured: bool, mara: bool, counsel: bool) -> void:
	title.hide()
	message.hide()
	tag.text = prompt
	tag.add_theme_font_size_override("font_size",22)
	marker.reset_size()
	marker.show()
	marker.position = Vector2((size.x-marker.size.x)/2,size.y-marker.size.y-90)
	var strip := controls.get_parent() as PanelContainer
	strip.modulate.a = 1
	strip.show()
	var location := "TRANSFER ROOM" if mara else ("LEGAL RECORDS" if counsel else "PRESS GALLERY")
	controls.text = location + "    /    W A S D   Move     E   Interact     Esc   Cursor" if captured else "Click to resume"
	strip.reset_size()
	strip.position = Vector2((size.x-strip.size.x)/2,size.y-78)
