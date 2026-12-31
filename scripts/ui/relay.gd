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
signal stage_changed
signal counsel_requested
signal booth_requested
signal finale_requested
signal dialogue(text: String)
signal committed
signal volume_changed(value: float)
const Story := preload("res://scripts/architect/transfer_story.gd")
const LEAD_COPY := {
	"cut_mara":"Show Mara the missing nine minutes",
	"shelf_mara":"Tell Mara which shelf holds the reel",
	"booth":"Book a private listening session for both",
	"cut_nia":"Give Nia the two conflicting records",
	"shelf_nia":"Tell Nia where to find the reel"
}
const FOLLOW_UP := {
	"case":"Send the case number for a public hearing",
	"receipt":"Send the slip to claim a sealed reel",
	"cut_nia":"Send the conflicting records",
	"shelf_nia":"Send the shelf number, 6B"
}
const PATHS := {
	"file":"If Mara reports the gap, Nia can request a public hearing.",
	"seal":"If Mara seals the reel, Nia can claim it privately.",
	"host":"If Mara stays, they can listen together.",
	"hold":"If Mara orders a recount, Nia can use shelf 6B."
}
var station := ""
var strategy := false
var channel := ""
var contingency := ""
var volume := 0.7

var session: Session
var first: Array[String] = []
var later := ""
var alternate := ""
var choice := ""
var paused := false
var _page: Control
var _left: VBoxContainer
var _right: VBoxContainer
var _status: Label
var _primary: Button


func begin(operation: Session) -> void:
	session = operation
	strategy = false
	channel = ""
	contingency = ""
	first.clear()
	later = session.reserved
	alternate = session.backup
	choice = ""
	paused = false
	station = ""
	_refresh()


func visit(id: String) -> void:
	station = id
	var line := Story.interaction(session,id)
	if id == "notice" and session.counsel_active:
		line += "\nAdrian\n“If I sign, they’ll see what I advised him to do. If I don’t, the register goes with the archive.”"
	elif id == "deck" and not session.authorized_press.is_empty():
		line += "\nNia\n“I’ve spent seven years reading what they said he did. I’m afraid I’ll hear them say it in his voice.”"
	dialogue.emit(line)
	choice = ""
	paused = false
	_refresh()


func cancel() -> void:
	if strategy and not session.release.is_empty():
		paused = not paused
		_refresh()
	elif strategy:
		strategy = false
		_refresh()
	elif session.actor() in ["elias","review"]:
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
	button.add_theme_font_size_override("font_size",22)
	var bg := UI.MINT if primary else Color("20343e")
	var fg := UI.INK if primary else UI.PAPER
	if selected:
		bg = Color("244c4b")
		fg = UI.MINT
	button.add_theme_stylebox_override("normal",UI.surface(bg,18,9,UI.MINT if selected else Color.TRANSPARENT))
	button.add_theme_stylebox_override("hover",UI.surface(Color("d0f6eb") if primary else Color("315157"),18,9,UI.MINT))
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
	var panel := UI.plate(parent,PANEL,30,22)
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	return UI.stack(panel,10)


func _refresh() -> void:
	if is_instance_valid(_page):
		remove_child(_page)
		_page.queue_free()
	_page = ColorRect.new()
	_page.color = Color("051219db") if session.actor() in ["elias","review"] else Color("07151e73")
	add_child(_page)
	_page.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	_page.add_child(margin)
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+side,106 if side in ["left","right"] else 68)
	var layout := UI.stack(margin,18)
	if paused:
		UI.label(layout,"THE LAST TRANSFER     /     PAUSED",24,UI.AMBER)
		_button(layout,"resume","Resume decision",cancel)
		return

	if not session.release.is_empty() and session.ending.is_empty():
		strategy = true
	if strategy:
		_final_strategy(layout)
		return
	if session.actor() in ["mara","nia","adrian"]:
		_participant(layout)
		return

	if session.survived:
		_final_review(layout)
		return
	var header := HBoxContainer.new()
	layout.add_child(header)
	var names := ["ELIAS VENN     /     ARCHITECT","","ELIAS VENN     /     ARCHITECT","","OPERATION REVIEW     /     THE LAST TRANSFER"]
	var identity := UI.label(header,names[session.stage],23,UI.AMBER)
	identity.size_flags_horizontal = SIZE_EXPAND_FILL
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 1
	slider.step = 0.01
	slider.value = volume
	slider.custom_minimum_size = Vector2(145,32)
	slider.value_changed.connect(_volume)
	UI.label(header,"Sound   ",20,UI.DIM)
	header.add_child(slider)
	UI.label(header,"     %s     /     Esc   Terrace" % Book.TIMES[session.stage],22,UI.DIM)
	var title := ["Get Nia into the listening booth","","What can Nia use now?","",
			"Reel recovered" if session.knows("nia","recording") else "The desk has closed"]
	UI.label(layout,title[session.stage],44)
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
		Stage.REVISE: _revision()
		Stage.RESOLVED: _resolution(footer)


func _volume(value: float) -> void:
	volume = value
	volume_changed.emit(value)


func _planning() -> void:
	UI.label(_left,"BEFORE THE CART LEAVES    ·    %d OF 2 MESSAGES" % first.size(),21,UI.MINT)
	UI.label(_left,"Mara can keep the reel here. She’ll need a reason to risk her crew’s jobs.",26,UI.PAPER,true)
	UI.label(_left,"The gap gives Mara grounds to file a report. The shelf number lets her seal the reel. A booking gives her a reason to stay.",22,UI.DIM,true)
	for id: String in Book.FIRST:
		var active := first.has(id)
		var prefix := "✓    " if active else "+     "
		var button := _button(_left,id,prefix+LEAD_COPY[id],_toggle.bind(id),active)
		if not active and first.size() >= 2:
			button.disabled = true
			button.tooltip_text = "Two sends before shift change. Withdraw a draft to free a slot."
	UI.label(_right,"AFTER MARA DECIDES    ·    ONE MESSAGE",21,UI.MINT)
	UI.label(_right,"Nia needs a reason for the press desk to let her hear the tape.",26,UI.PAPER,true)
	UI.label(_right,"A report gives her a case number. A sealed reel needs a claim slip. You can change this message after Mara acts.",22,UI.DIM,true)
	_followups(Book.LATER)
	if later in ["receipt","case"]:
		UI.label(_right,"IF THAT FAILS    /    SAME DELIVERY SLOT",19,UI.AMBER)
		var alternatives := HBoxContainer.new()
		_right.add_child(alternatives)
		for id: String in ["cut_nia","shelf_nia"]:
			var text := "Index" if id=="cut_nia" else "Shelf 6B"
			var button := _button(alternatives,"backup_"+id,text,_backup.bind(id),alternate==id)
			button.disabled = first.has(id)
			button.size_flags_horizontal = SIZE_EXPAND_FILL
		UI.label(_right,"Select again to remove the backup.",18,UI.DIM)
	_primary.text = "Send & play as Mara"
	_status.text = session.validate(first,later,alternate)
	_primary.disabled = not _status.text.is_empty()
	if not first.is_empty():
		var rationale := _forecast()
		_status.text = rationale if not _primary.disabled else rationale+" Choose a follow-up."


func _forecast() -> String:
	var paths := PackedStringArray()
	var facts := []
	for lead: String in first:
		if Book.LEADS[lead].to.has("nia"):
			facts.append(Book.LEADS[lead].fact)
	for result: String in Book.ROUTES:
		var needed: String = Book.ENGINEER[result].get("needs","")
		if not needed.is_empty() and not first.any(func(lead): return Book.LEADS[lead].fact == needed and Book.LEADS[lead].to.has("mara")):
			continue
		var possible := facts.duplicate()
		var queued := later if not later.is_empty() and Book.LEADS[later].get("requires",result)==result else alternate
		if not queued.is_empty():
			possible.append(Book.LEADS[queued].fact)
		var rule: Array = Book.ROUTES[result]
		if rule.slice(1).any(func(fact): return possible.has(fact)):
			paths.append(PATHS[result])
	if paths.is_empty():
		if first.has("cut_mara"):
			return "The gap lets Mara file a report. Nia would need the case number or the same records."
		if first.has("shelf_mara"):
			return "Mara can seal the reel. Nia would need the claim slip."
		if first.has("booth"):
			return "Mara can stay with Nia. Nia would need the records or the shelf number."
		return "Mara may delay for a recount. Nia would need the shelf number to listen."
	return " ".join(paths) + " Mara can still send the cart."


func _backup(id: String) -> void:
	alternate = "" if alternate==id else id
	_refresh()


func _toggle(id: String) -> void:
	if first.has(id):
		first.erase(id)
	elif first.size() < 2:
		first.append(id)
		if id == later:
			later = ""
			alternate = ""
		if id == alternate:
			alternate = ""
	_refresh()


func _followups(options: Array) -> void:
	for id: String in options:
		var active := later == id
		var copy: String = FOLLOW_UP[id]
		if session.stage == Stage.PLAN and id in ["case","receipt"]:
			var needed := "cut_mara" if id=="case" else "shelf_mara"
			if not first.has(needed):
				copy += "   ·   unavailable so far"
		if session.stage == Stage.REVISE and not session.condition_met(id):
			copy += "   ·   unavailable"
		if first.has(id):
			copy += "     ·     already sent"
		var button := _button(_right,"later_"+id,("QUEUE    " if active else "+     ")+copy,_reserve.bind(id),active)
		button.disabled = first.has(id)


func _reserve(id: String) -> void:
	if later != id and session.stage == Stage.PLAN:
		alternate = ""
	later = id
	_refresh()


func _participant(layout: VBoxContainer) -> void:
	var mara := session.stage == Stage.ENGINEER
	var name := "MARA VALE    /    TRANSFER ROOM" if mara else "NIA    /    PRESS GALLERY"
	if session.counsel_active:
		name = "ADRIAN    /    LEGAL RECORDS"
	var top := HBoxContainer.new()
	layout.add_child(top)
	var title := UI.label(top,name+"    /    "+("18:56" if session.counsel_active else Book.TIMES[session.stage]),24,UI.AMBER)
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	_button(top,"back","Back to room",exit_requested.emit)
	var spacer := Control.new()
	spacer.size_flags_vertical = SIZE_EXPAND_FILL
	layout.add_child(spacer)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",36)
	layout.add_child(row)
	_left = _column(row)
	UI.label(_left,Story.interaction(session,station),24,UI.PAPER,true)
	if station == "notice" and session.counsel_active:
		_right = _column(row)
		UI.label(_right,"Adrian\n“If I sign, they’ll see what I advised him to do. If I don’t, the register goes with the archive.”",25,UI.PAPER,true)
		_button(_right,"request","File a preservation request",_counsel.bind("request"))
		_button(_right,"retain","Keep my notes private",_counsel.bind("retain"))
		return
	if station=="deck" and not session.authorized_press.is_empty():
		_right = _column(row)
		UI.label(_right,"Nia\n“I’ve spent seven years reading what they said he did. I’m afraid I’ll hear them say it in his voice.”",24,UI.PAPER,true)
		_button(_right,"listen","Play the dispatch reel",_listen,false,true)
		_button(_right,"walk_away","Leave the tape untouched",_decline)
		return
	if station != "decision":
		return
	if not session.mail().is_empty():
		UI.label(_left,"Phone and documents available at the workstations.",18,UI.DIM,true)
	_right = _column(row)
	var ids: Array = session.engineer_choices() if mara else session.press_choices()
	if not session.authorized_press.is_empty():
		ids = ["decline"]
	var options := Book.ENGINEER if mara else Book.PRESS
	for id: String in ids:
		var active := id == choice
		_button(_right,id,("SELECTED    " if active else "    ")+options[id].choice,_select.bind(id),active)
	if not choice.is_empty():
		UI.label(_right,options[choice].cost,23,UI.AMBER,true)
	elif not mara and ids.size() == 1:
		UI.label(_right,"I can’t meet the desk’s conditions tonight.",23,UI.DIM,true)
	_primary = _button(_right,"commit","Confirm decision",_advance,false,true)
	_primary.disabled = choice.is_empty()
	if not mara and not choice.is_empty() and choice!="decline":
		_primary.text = "Take the reel to Booth 4"


func _listen() -> void:
	if session.resolve_press(session.authorized_press):
		stage_changed.emit()


func _decline() -> void:
	if session.resolve_press("decline"):
		stage_changed.emit()


func _counsel(id: String) -> void:
	if session.resolve_counsel(id):
		stage_changed.emit()


func _select(id: String) -> void:
	choice = id
	_refresh()


func _history() -> void:
	UI.label(_left,"COMMITTED HISTORY     /     CAUSES",21,UI.MINT)
	var indices := {}
	var ledger := ScrollContainer.new()
	ledger.size_flags_vertical = SIZE_EXPAND_FILL
	ledger.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_left.add_child(ledger)
	var entries := UI.stack(ledger,9)
	entries.size_flags_horizontal = SIZE_EXPAND_FILL
	for event in session.history():
		var n := indices.size()+1
		indices[event.id] = str(n)
		var refs := PackedStringArray()
		for cause in event.causes:
			refs.append(indices[cause])
		var line := "%02d     %s     %s" % [n,event.time,event.text]
		if not refs.is_empty():
			line += "    /    from " + ", ".join(refs)
		UI.label(entries,line,20,UI.PAPER,true)
	UI.label(_left,"Each cause points to an earlier event.",19,UI.DIM)


func _revision() -> void:
	_history()
	UI.label(_right,"18:49    /    FOLLOW-UP FOR NIA",21,UI.MINT)
	UI.label(_right,Book.ENGINEER[session.transfer].notice,27,UI.PAPER,true)
	var reason := {
		"file":"The report makes a public hearing possible. Nia needs the case number or the conflicting records.",
		"seal":"Only the claim slip will open the seal. Nia can listen alone, but Mara’s initials are on it.",
		"host":"Mara is waiting in Booth 4. Nia must bring the records or the shelf number.",
		"hold":"The desk is still open. Give Nia the shelf number so she can use her press card.",
		"leave":"The cart is gone. No message can reopen this desk. Nia can still investigate the record."
	}
	UI.label(_right,reason[session.transfer],23,UI.DIM,true)
	_followups(session.remaining())
	_primary.text = "Send & play as Nia"
	_status.text = "Mara’s choice stands. You can change only the last message."
	if session.transfer=="leave":
		_status.text = "The desk is closed. The public register may still help."
	if session.delivery_for(later)!=later and not session.delivery_for(later).is_empty():
		_status.text = "Mara took a different route. Nia will get your backup instead."
		_primary.text = "Use backup"
	elif not session.condition_met(later):
		_status.text = "Mara took a different route. Choose another message or continue without sending."
		_status.add_theme_color_override("font_color",UI.AMBER)
		_primary.text = "Continue without sending"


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
		UI.label(_right,"The sound of that night is still locked away.",26,UI.PAPER,true)
	if session.counsel_decision.is_empty():
		UI.label(_right,"Adrian represented Nia’s father. He still has his copy of the inquiry file.",23,UI.AMBER,true)
	else:
		UI.label(_right,session.history().back().text,23,UI.AMBER,true)
	_status.text = "The transfer is over. Investigate the register, then return to Elias for the final broadcast."
	if session.counsel_decision.is_empty():
		_button(footer,"adrian","Play as Adrian",counsel_requested.emit)
	else:
		_button(footer,"finale","Final broadcast",_start_strategy)
	_button(footer,"replay","Replay separately",replay_requested.emit)
	_primary.text = "Return to terrace"


func _start_strategy() -> void:
	dialogue.emit("Elias\n“One last transmission before midnight. They’ll trace it to me. I need a way off this roof if they take the key.”")
	strategy = true
	_refresh()


func _set_draft(id: String) -> void:
	if id in ["lift","cradle"]:
		contingency = id
	else:
		channel = id
	_refresh()


func _final_strategy(layout: VBoxContainer) -> void:
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation",24)
	if session.release.is_empty():
		UI.label(layout,"23:41    /    ELIAS VENN    /    MERIDIAN TERRACE",23,UI.AMBER)
		UI.label(layout,"The last broadcast",49)
		UI.label(layout,"“One last transmission before midnight. They’ll trace it to me. I need a way off this roof if they take the key.”",27,UI.PAPER,true)
		layout.add_child(columns)
		_left = _column(columns)
		_right = _column(columns)
		UI.label(_left,"ONE FLOOR BELOW THE PARAPET",22,UI.MINT)
		UI.label(_left,"A maintenance crew left two ways down. I can park one beneath the north rail. The street won’t see it.",25,UI.PAPER,true)
		_button(_left,"lift","Hold the service lift",_set_draft.bind("lift"),contingency=="lift")
		_button(_left,"cradle","Lock the window cradle",_set_draft.bind("cradle"),contingency=="cradle")
		UI.label(_right,"WHO GETS THE AUDIT?",22,UI.MINT)
		UI.label(_right,"Every message is signed. The newsroom can publish the origin. Counsel can put it before a judge.",25,UI.PAPER,true)
		_button(_right,"open","Open the audit to the press",_set_draft.bind("open"),channel=="open")
		_button(_right,"escrow","Deposit it with counsel",_set_draft.bind("escrow"),channel=="escrow")
		_primary = _button(layout,"broadcast","Commit preparations",_broadcast,false,true)
		_primary.disabled = contingency.is_empty() or channel.is_empty()
		UI.label(layout,"Choose a way down and an audit recipient. Esc returns to the transfer review.",22,UI.DIM)
		return
	UI.label(layout,"23:51    /    NIA    /    NEWSROOM",23,UI.AMBER)
	UI.label(layout,"The signature",49)
	UI.label(layout,"Adrian matched the relay’s signature to Elias Venn. The messages came from him.",28,UI.PAPER,true)
	layout.add_child(columns)
	_left = _column(columns)
	_right = _column(columns)
	UI.label(_left,"WHAT I CAN PROVE",22,UI.MINT)
	UI.label(_left,Book.PRESS[session.decision].event,27,UI.PAPER,true)
	if session.knows("nia","order"):
		UI.label(_left,"The preserved register verifies the routing order. Director Saye signed it.",25,UI.PAPER,true)
	else:
		UI.label(_left,"Adrian has a copy of the order. Without the register, we can’t verify the signature.",25,UI.PAPER,true)
	UI.label(_right,"WHAT I CAN PUT ON AIR",22,UI.MINT)
	if session.knows("nia","recording"):
		UI.label(_right,"Dad’s voice will be public. So will the risk to the people who helped me.",25,UI.PAPER,true)
		_button(_right,"publish","Broadcast the excerpt",_publish.bind("publish"))
	else:
		UI.label(_right,"I have no recording. I can report the missing minutes and the inquiry’s false account.",25,UI.PAPER,true)
	_button(_right,"protect","Report the record only",_publish.bind("protect"))
	UI.label(layout,"Nia\n“We go live before midnight. Then I want Elias to answer for those messages.”",22,UI.DIM)


func _broadcast() -> void:
	if session.prepare_exit(contingency) and session.commit_broadcast(channel):
		dialogue.emit("Nia\n“We go live before midnight. Then I want Elias to answer for those messages.”")
		committed.emit()
		_refresh()


func _publish(id: String) -> void:
	if session.publish(id):
		strategy = false
		finale_requested.emit()


func _final_review(layout: VBoxContainer) -> void:
	UI.label(layout,"AFTER THE CREDITS    /    YOUR OPERATION",23,UI.AMBER)
	UI.label(layout,"What survived",46)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation",24)
	layout.add_child(columns)
	_left = _column(columns)
	_right = _column(columns)
	UI.label(_left,"THE TRANSFER",21,UI.MINT)
	UI.label(_left,"First delivery    /    " + session.history()[0].text,22,UI.DIM,true)
	UI.label(_left,Book.ENGINEER[session.transfer].event,26,UI.PAPER,true)
	UI.label(_left,Book.PRESS[session.decision].event,25,UI.PAPER,true)
	UI.label(_left,"Adrian preserved the register." if session.counsel_decision=="request" else "Adrian kept his notes private.",25,UI.PAPER,true)
	UI.label(_left,preload("res://scripts/architect/finale.gd").RESULTS[session.ending],25,UI.AMBER,true)
	UI.label(_right,"THE CONTINGENCY",21,UI.MINT)
	UI.label(_right,"The relay exposed Elias publicly." if session.release=="open" else "Counsel took the relay audit to court.",25,UI.PAPER,true)
	UI.label(_right,"Adrian put his own advice on record and revoked the key. Elias lost the relay even though he survived.",25,UI.PAPER,true)
	UI.label(_right,"The service lift was waiting below the rail." if session.route=="lift" else "The window cradle was locked below the rail.",25,UI.PAPER,true)
	var next := "Try booking Booth 4 and sending Nia a shelf number. Who would hear the tape with her?"
	if session.decision=="witness":
		next = "Try sealing the reel and sending the slip. Who would know the voice then?"
	if session.decision=="decline":
		next = "Try delaying the cart and sending Nia a shelf reference. She can listen alone."
	UI.label(_right,next,23,UI.DIM,true)
	_button(layout,"replay","Replay operation",replay_requested.emit,false,true)


func _advance() -> void:
	var ok := false
	match session.stage:
		Stage.PLAN: ok = session.execute(first,later,alternate)
		Stage.ENGINEER: ok = session.resolve_engineer(choice)
		Stage.REVISE: ok = session.dispatch(later)
		Stage.PRESS:
			if choice!="decline":
				if session.authorize_press(choice):
					booth_requested.emit()
				return
			ok = session.resolve_press(choice)
		Stage.RESOLVED:
			exit_requested.emit()
			return
	if ok:
		choice = ""
		station = ""
		paused = false
		stage_changed.emit()
