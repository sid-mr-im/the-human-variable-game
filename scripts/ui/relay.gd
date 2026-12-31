extends Control
## Presentation and draft selections only. The session validates every commit.

const UI := preload("res://scripts/ui/style.gd")
const Session := preload("res://scripts/architect/archive_operation.gd")
const Book := Session.Book
const Stage := Session.Stage
const PANEL := Color("13242eef")
const BORDER := Color("49706f")

signal exit_requested
signal replay_requested

var session: Session
var first: Array[String] = []
var later := ""
var choice := ""
var paused := false
var _page: Control
var _left: VBoxContainer
var _right: VBoxContainer
var _status: Label
var _primary: Button


func begin(operation: Session) -> void:
	session = operation
	first.clear()
	later = ""
	choice = ""
	paused = false
	_refresh()


func cancel() -> void:
	if session.actor() in ["elias","review"]:
		exit_requested.emit()
	else:
		paused = not paused
		_refresh()


func _button(parent: Node, id: String, copy: String, action: Callable,
		selected := false, primary := false) -> Button:
	var button := Button.new()
	button.name = id
	button.text = copy
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER if primary else HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size",24)
	var bg := UI.MINT if primary else Color("20343e")
	var fg := UI.INK if primary else UI.PAPER
	if selected:
		bg = Color("244c4b")
		fg = UI.MINT
	button.add_theme_stylebox_override("normal",UI.surface(bg,22,14,UI.MINT if selected else Color.TRANSPARENT))
	button.add_theme_stylebox_override("hover",UI.surface(Color("d0f6eb") if primary else Color("315157"),22,14,UI.MINT))
	button.add_theme_stylebox_override("pressed",UI.surface(UI.AMBER,22,14))
	button.add_theme_stylebox_override("focus",UI.surface(Color.TRANSPARENT,0,0,UI.AMBER))
	button.add_theme_stylebox_override("disabled",UI.surface(Color("1c2b33"),22,14))
	button.add_theme_color_override("font_color",fg)
	button.add_theme_color_override("font_hover_color",fg)
	button.add_theme_color_override("font_pressed_color",UI.INK)
	button.add_theme_color_override("font_disabled_color",Color("8499a1"))
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _column(parent: Node) -> VBoxContainer:
	var panel := UI.plate(parent,PANEL,36,30)
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	return UI.stack(panel,13)


func _refresh() -> void:
	if is_instance_valid(_page):
		remove_child(_page)
		_page.queue_free()
	_page = ColorRect.new()
	_page.color = Color("051219db") if session.actor() in ["elias","review"] else Color("09161d")
	add_child(_page)
	_page.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	_page.add_child(margin)
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+side,106 if side in ["left","right"] else 68)
	var layout := UI.stack(margin,24)
	if paused:
		UI.label(layout,"THE LAST TRANSFER     /     PAUSED",24,UI.AMBER)
		_button(layout,"resume","Resume decision",cancel)
		return

	var header := HBoxContainer.new()
	layout.add_child(header)
	var names := ["ELIAS VENN     /     ARCHITECT","MARA VALE     /     ARCHIVE ENGINEER",
			"ELIAS VENN     /     ARCHITECT","NIA     /     INVESTIGATIVE REPORTER","OPERATION REVIEW     /     THE LAST TRANSFER"]
	var identity := UI.label(header,names[session.stage],23,UI.AMBER)
	identity.size_flags_horizontal = SIZE_EXPAND_FILL
	var key := "Pause" if session.actor() in ["mara","nia"] else "Terrace"
	UI.label(header,"%s         /         Esc   %s" % [Book.TIMES[session.stage],key],22,UI.DIM)
	var title := ["The last transfer","Before the cart leaves","One message left","The listening desk",
			"Reel recovered" if session.knows("nia","recording") else "The desk has closed"]
	UI.label(layout,title[session.stage],51)
	var columns := HBoxContainer.new()
	layout.add_child(columns)
	columns.size_flags_vertical = SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation",28)
	_left = _column(columns)
	_right = _column(columns)
	var footer := HBoxContainer.new()
	layout.add_child(footer)
	footer.add_theme_constant_override("separation",24)
	_status = UI.label(footer,"",23,UI.DIM,true)
	_status.size_flags_horizontal = SIZE_EXPAND_FILL
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_primary = _button(footer,"commit","",_advance,false,true)
	_primary.custom_minimum_size = Vector2(330,70)
	match session.stage:
		Stage.PLAN: _planning()
		Stage.ENGINEER, Stage.PRESS: _participant()
		Stage.REVISE: _revision()
		Stage.RESOLVED: _resolution(footer)


func _planning() -> void:
	UI.label(_left,"01    /    SEND NOW                                       %d OF 2" % first.size(),21,UI.MINT)
	UI.label(_left,"Get the restricted blackout recording to Nia before the tower archive closes.",28,UI.PAPER,true)
	UI.label(_left,"Mara can flag an altered index or seal a reel by shelf. A booth lets them meet if Nia brings a lead.",23,UI.DIM,true)
	for id: String in Book.FIRST:
		var active := first.has(id)
		var prefix := "✓     " if active else "+     "
		var button := _button(_left,id,prefix+Book.LEADS[id].label,_toggle.bind(id),active)
		if not active and first.size() >= 2:
			button.disabled = true
			button.tooltip_text = "Remove one of the two selected actions first."
	UI.label(_right,"02    /    RESERVE FOR NIA",21,UI.MINT)
	UI.label(_right,"After Mara’s shift decision",28)
	UI.label(_right,"Queue one follow-up. You can revise it after the transfer board updates. A failed condition sends nothing.",23,UI.DIM,true)
	_followups(Book.LATER)
	_primary.text = "Send & play as Mara"
	_status.text = session.validate(first,later)
	_primary.disabled = not _status.text.is_empty()
	if not _primary.disabled:
		_status.text = "Only the first delivery becomes permanent. Mara decides what to do next."


func _toggle(id: String) -> void:
	if first.has(id):
		first.erase(id)
	elif first.size() < 2:
		first.append(id)
		if id == later:
			later = ""
	_refresh()


func _followups(options: Array) -> void:
	for id: String in options:
		var active := later == id
		var copy: String = Book.LEADS[id].label.trim_prefix("Nia       /    ")
		if first.has(id):
			copy += "     ·     already selected"
		var button := _button(_right,"later_"+id,("✓     " if active else "+     ")+copy,_reserve.bind(id),active)
		button.disabled = first.has(id)


func _reserve(id: String) -> void:
	later = id
	_refresh()


func _participant() -> void:
	var mara := session.stage == Stage.ENGINEER
	var place := "TRANSFER FLOOR" if mara else "PRESS GALLERY"
	UI.label(_left,"VESPER BROADCAST     /     "+place,21,UI.MINT)
	var thought := "They want my signature before the last cart goes. Last time a reel vanished, they blamed the night crew."
	if not mara:
		thought = "Seven years ago they put my father’s name under the word ‘malfunction’. I want to hear the dispatch tape for myself."
	UI.label(_left,thought,29,UI.PAPER,true)
	UI.label(_left,"INBOX",20,UI.AMBER)
	var mail := session.mail()
	if mail.is_empty():
		UI.label(_left,"No new messages.",23,UI.DIM)
	for line in mail:
		UI.label(_left,line,23,UI.DIM,true)
	if not mara:
		UI.label(_left,"TRANSFER BOARD",20,UI.AMBER)
		UI.label(_left,Book.ENGINEER[session.transfer].notice,24,UI.PAPER,true)
	UI.label(_right,"MY DECISION",21,UI.MINT)
	var ids: Array = session.engineer_choices() if mara else session.press_choices()
	var options := Book.ENGINEER if mara else Book.PRESS
	for id: String in ids:
		var active := id == choice
		_button(_right,id,("✓     " if active else "›     ")+options[id].choice,_select.bind(id),active)
	if not choice.is_empty():
		UI.label(_right,options[choice].cost,25,UI.AMBER,true)
	elif not mara and ids.size() == 1:
		UI.label(_right,"I can’t meet the desk’s conditions tonight.",24,UI.DIM,true)
	_primary.text = "Confirm decision"
	_primary.disabled = choice.is_empty()
	_status.text = "Choose an action to see what it costs." if choice.is_empty() else "This decision will stand."


func _select(id: String) -> void:
	choice = id
	_refresh()


func _history() -> void:
	UI.label(_left,"COMMITTED HISTORY     /     CAUSES",21,UI.MINT)
	var indices := {}
	for event in session.history():
		var n := indices.size()+1
		indices[event.id] = str(n)
		var refs := PackedStringArray()
		for cause in event.causes:
			refs.append(indices[cause])
		var line := "%02d     %s     %s" % [n,event.time,event.text]
		if not refs.is_empty():
			line += "    ←    " + ", ".join(refs)
		UI.label(_left,line,22,UI.PAPER,true)
	UI.label(_left,"Arrows refer to earlier event numbers.",19,UI.DIM)


func _revision() -> void:
	_history()
	UI.label(_right,"18:49    /    FOLLOW-UP FOR NIA",21,UI.MINT)
	UI.label(_right,Book.ENGINEER[session.transfer].notice,27,UI.PAPER,true)
	UI.label(_right,"Keep the queued message or select a replacement.",22,UI.DIM,true)
	_followups(session.remaining())
	_primary.text = "Send & play as Nia"
	_status.text = "Mara’s decision is final. The first delivery stays in effect."
	if not session.condition_met(later):
		_status.text = "Condition unmet. Choose another message or continue without sending one."
		_status.add_theme_color_override("font_color",UI.AMBER)
		_primary.text = "Let it lapse & continue"


func _resolution(footer: Node) -> void:
	_history()
	UI.label(_right,"TRANSFER OUTCOME",21,UI.MINT)
	UI.label(_right,Book.PRESS[session.decision].event,28,UI.PAPER,true)
	if session.knows("nia","recording"):
		UI.label(_right,"DISPATCH AUDIO     /     EXCERPT",20,UI.AMBER)
		UI.label(_right,"“Eastbank is still waiting.”\n\n“Keep the buses at the Exchange.”",32,UI.PAPER,true)
		UI.label(_right,"Nia has the original. She still needs to identify who gave the order.",24,UI.DIM,true)
	else:
		UI.label(_right,Book.ENGINEER[session.transfer].notice,24,UI.DIM,true)
		UI.label(_right,"The paper trail survives. The sound of that night is still locked away.",26,UI.PAPER,true)
	_status.text = "Operation complete. Replaying starts a separate attempt."
	_button(footer,"replay","Replay operation",replay_requested.emit)
	_primary.text = "Return to terrace"


func _advance() -> void:
	var ok := false
	match session.stage:
		Stage.PLAN: ok = session.execute(first,later)
		Stage.ENGINEER: ok = session.resolve_engineer(choice)
		Stage.REVISE: ok = session.dispatch(later)
		Stage.PRESS: ok = session.resolve_press(choice)
		Stage.RESOLVED:
			exit_requested.emit()
			return
	if ok:
		choice = ""
		_refresh()
