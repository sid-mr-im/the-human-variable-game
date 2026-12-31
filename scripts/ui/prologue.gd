extends Control

const UI := preload("res://scripts/ui/style.gd")
const LINES := [
	"VESPER",
	"Parent\n“In Vesper, when a ferry leaves someone behind, the captain rings twice.”",
	"Child\n“What’s the second bell for?”",
	"Parent\n“It means, I’m coming back.”",
	"EASTBANK    ·    SEVEN YEARS AGO\nThe Nine-Minute Blackout",
	"Child\n“Mum, the water’s on the steps.”",
	"Parent\n“Up here. The buses will take us uphill.”",
	"Child\n“Mum, that’s our bus.”",
	"Parent\n“It is. Wave at him.”",
	"Child\n“He saw us.”",
	"EASTBANK    ·    EVACUATION\nThe buses turned away. The flood cut off the road.\nPeople drowned in Eastbank.",
	"Inquiry chair\n“A fault sent the buses to the financial district.\nThe dispatcher failed to correct it.”",
	"Nia\n“Dad, tell them what you told me.”",
	"Inquiry chair\n“The recording is missing. We have the written log.”",
	"THE DISPATCH INDEX\nSomeone cut nine minutes from the record.",
	"VESPER    ·    TONIGHT, 18:42\nAt midnight the tower goes offline.",
	"Elias    ·    Thought\n“Four minutes. If Mara signs that cart out,\nNia loses her last chance to hear her father.”",
	"Elias    ·    Thought\n“Mara, you can stop it. I just need you to look.”"
]
const STARTS := [0.0,1.6,7.0,9.0,12.0,15.5,18.2,21.9,24.4,26.5,28.5,32.2,39.1,42.1,46.6,50.9,54.4,62.2]
const PRESENT := 50.9
const DURATION := 67.2
const PANELS := [0,0,0,0,5,5,5,1,1,1,1,2,2,2,3,4,4,4]
signal line_changed(text: String)
var panel_index := -1
var paper := ColorRect.new()
var sheet: Texture2D
var surge: Texture2D
var art := TextureRect.new()
var caption: Label
var speaker: Label
var title: Label
var slide := -1
var skip: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	var path := "res://assets/prologue.jpg"
	if ResourceLoader.exists(path):
		sheet = load(path)
	if ResourceLoader.exists("res://assets/eastbank.jpg"):
		surge = load("res://assets/eastbank.jpg")
	paper.color = Color("07141d")
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(paper)
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	var panel := UI.plate(self,Color("08141ded"),42,24)
	var text := UI.stack(panel,6)
	speaker = UI.label(text,"",21,UI.AMBER)
	speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption = UI.label(text,"",35)
	title = UI.label(self,"THE HUMAN VARIABLE",64)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_shadow_color",Color("07141d"))
	title.add_theme_constant_override("shadow_offset_y",3)
	title.hide()
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	skip = UI.label(self,"Space    Skip",21,UI.PAPER)
	skip.mouse_filter = Control.MOUSE_FILTER_IGNORE


func frame(time: float, reduced: bool) -> void:
	visible = time < DURATION+3.6
	title.visible = time >= DURATION
	title.position = Vector2(0,size.y*0.18)
	title.size.x = size.x
	title.modulate.a = smoothstep(DURATION,DURATION+0.6,time)*(1.0-smoothstep(DURATION+2.6,DURATION+3.6,time))
	if title.visible:
		caption.get_parent().get_parent().hide()
		return
	if not visible:
		return
	skip.position = Vector2(44,size.y-68)
	skip.visible = time < PRESENT
	var index := 0
	for i in STARTS.size():
		if time >= STARTS[i]:
			index = i
	var panel_id: int = PANELS[index]
	var fraction := clampf((time-[0,21.9,32.2,46.6,PRESENT,12][panel_id])/[12,10.3,14.4,4.3,16.3,9.9][panel_id],0,1)
	if slide != index:
		slide = index
		var raw: String = LINES[index]
		var dialogue := raw.contains("“")
		speaker.visible = dialogue
		speaker.text = raw.get_slice("“",0).strip_edges().to_upper()
		speaker.add_theme_color_override("font_color",UI.MINT if raw.contains("Thought") else UI.AMBER)
		caption.text = raw.get_slice("“",1).trim_suffix("”") if dialogue else raw
		line_changed.emit(raw)
	if panel_id != panel_index:
		panel_index = panel_id
		if panel_id == 5:
			art.texture = surge
		elif sheet and panel_id < 4:
			var atlas := AtlasTexture.new()
			var half := sheet.get_size()/2
			atlas.atlas = sheet
			atlas.region = Rect2(Vector2(panel_id%2,panel_id/2)*half+Vector2.ONE*4,half-Vector2.ONE*8)
			art.texture = atlas
	paper.visible = panel_id != 4 and art.texture != null
	art.visible = paper.visible
	var scale_factor := 1.04 if reduced else 1.04+fraction*0.09
	var width := maxf(size.x,size.y*1.78)
	art.size = Vector2(width,width/1.78)*scale_factor
	art.position = (size-art.size)*0.5
	if not reduced:
		art.position.x += (fraction-0.5)*size.x*0.035
		art.position.y += (fraction-0.5)*size.y*0.022
	art.modulate.a = minf(smoothstep(0,0.045,fraction),1-smoothstep(0.96,1,fraction))
	var panel := caption.get_parent().get_parent() as PanelContainer
	panel.size = Vector2(minf(size.x-60,1390),0)
	panel.position = Vector2((size.x-panel.size.x)/2,size.y-panel.size.y-142)
	panel.modulate.a = 1.0
