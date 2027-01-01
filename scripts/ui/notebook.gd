extends PanelContainer
## Appointments remain local until the player signs. The operation validates the whole draft.
signal signed
const Bell := preload("res://scripts/architect/bell.gd")
const HEAD := {"arrange":"Encounter","material":"Evidence","reserve":"One clerk","condition":"Nia","fallback":"If no notice"}
const TIPS := {
	"arrange":"I can bring one person to the bench or call counsel away. Whoever signs as witness has to stay.",
	"material":"A public filing carries my name. Adrian can demand an independent witness. The pay slip isn’t mine to circulate.",
	"reserve":"The same clerk can’t witness both a disputed box and the order in legal records.",
	"condition":"The press window closes at 18:54. I can’t schedule a call on the strength of a private decision.",
	"fallback":"I can still change this booking after the van leaves. I can’t call a witness back from the cart."}
var draft := {}
var early := false
var copy := false
var operation: Bell
var list := VBoxContainer.new()
var footer := Label.new()
var submit: Button

func open(s: Bell) -> void:
	operation = s
	draft.clear()
	early = false
	copy = false
	if not list.get_parent():
		var paper := StyleBoxFlat.new()
		paper.bg_color = Color("101f27")
		paper.content_margin_left = 40
		paper.content_margin_right = 40
		paper.content_margin_top = 30
		paper.content_margin_bottom = 30
		add_theme_stylebox_override("panel",paper)
		add_child(list)
		list.add_theme_constant_override("separation",16)
	show()
	draw_sheet()

func word(parent: Control, value: String, width: int) -> Label:
	var l := Label.new()
	l.text = value
	l.custom_minimum_size.x = width
	l.add_theme_color_override("font_color",Color("f0c48a"))
	l.add_theme_font_size_override("font_size",26)
	parent.add_child(l)
	return l

func key(parent: Control, title: String, cb: Callable, active := false) -> Button:
	var b := Button.new()
	b.text = title
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size.y = 85
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size",24)
	var box := StyleBoxFlat.new()
	box.bg_color = Color("256052" if active else "233946")
	box.content_margin_left = 12
	box.content_margin_right = 12
	b.add_theme_stylebox_override("normal",box)
	parent.add_child(b)
	b.pressed.connect(cb)
	return b

func draw_sheet(focus := "") -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	word(list,"VENN     /     18:35      •      Keep 6B here or give Nia a way to investigate without it.",0)
	var actions := operation.draft_options()
	var order := Bell.ROWS.duplicate()
	if not early:
		order[0]="material"
		order[1]="arrange"
	var clock := ["18:36","18:40","18:42","18:51","18:49"]
	var chosen: Button
	for i in order.size():
		var row: String = order[i]
		var strip := HBoxContainer.new()
		list.add_child(strip)
		word(strip,clock[i]+"   "+HEAD[row],305)
		for id: String in actions[row]:
			var b := key(strip,actions[row][id][0],select.bind(row,id),draft.get(row)==id)
			b.focus_entered.connect(hint.bind(row))
			b.mouse_entered.connect(hint.bind(row))
			if focus==id or not chosen: chosen=b
	var tools := HBoxContainer.new()
	list.add_child(tools)
	key(tools,"Swap meeting and filing",swap)
	key(tools,"Copy Nia on evidence",toggle,copy)
	key(tools,"Clear sheet",open.bind(operation))
	submit = key(tools,"Send appointments",commit,true)
	submit.disabled = draft.size()!=5 or (copy and draft.get("material")=="paystub")
	footer = word(list,"",0)
	footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chosen.grab_focus()
	hint("material")

func hint(row: String) -> void:
	if footer:
		footer.text = "Leon hasn’t agreed to share his pay slip. Remove the copy or change the evidence." if copy and draft.get("material")=="paystub" else TIPS[row]

func select(row: String, id: String) -> void:
	if draft.get(row)==id: draft.erase(row)
	else: draft[row]=id
	draw_sheet(id)
	hint(row)

func swap() -> void:
	early = not early
	draw_sheet()

func toggle() -> void:
	copy = not copy
	draw_sheet()

func commit() -> void:
	if visible and operation.submit_plan(draft,early,copy):
		hide()
		signed.emit()
