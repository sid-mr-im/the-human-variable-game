extends StaticBody3D
## One floor plan per participant. The simulation supplies every private receipt.
const Staff := preload("res://scripts/player/staff.gd")
const F := preload("res://scripts/world/forms.gd")
const Session := preload("res://scripts/architect/archive_operation.gd")
const LEON := preload("res://assets/characters/leon.glb")
const INEZ := preload("res://assets/characters/inez.glb")
const MARA := preload("res://assets/characters/mara.glb")
const CONTACT := preload("res://assets/shaders/contact.gdshader")
const Book := Session.Book
const FOCUS := 2.05
var session: Session
var mara: bool
var counsel: bool
var stations := {}
var read := {}
var door: AnimatableBody3D
var door_target := 0.0
var trolley: Node3D
var wheels: Array[Node3D] = []
var deck: Node3D
var colleague: Staff
var nameplate: Label3D
var witness: Staff
var decision_point := Vector3(0.48,0,-1.45)
var floor_mat: Material
var wood: Material
var steel: Material
var wall := F.finish("899397")
var shade := F.shaded(CONTACT)
var black := F.finish("16252b",0.28)
var paper := F.finish("e1d8bd")
var amber := F.finish("ffbf6e",0.1,1.25)
var blue := F.finish("95e6de",0,0.9)
var white := F.finish("faf2d8",0,1.6)
var lamp: OmniLight3D
var reels: Array[Node3D] = []
var playback := false
var face_target := Vector3.ZERO


func setup(operation: Session, finishes: RefCounted) -> void:
	session = operation
	mara = session.stage == Session.Stage.ENGINEER
	counsel = session.actor()=="adrian"
	floor_mat = finishes.paving
	wood = finishes.timber
	steel = finishes.aluminium
	_shell()
	if counsel:
		_workstation(Vector3(-3.8,0,1.7))
		_station("file",Vector3(-3.4,0,1.7),"Read my inquiry file")
		_sign(self,Vector3(-3.4,1.6,1.7),"COUNSEL   /   ORIGINAL",Color.WHITE)
		_station("notice",Vector3(0,0,-1.45),"Examine public transfer board")
		_solid(Vector3(0,1.18,-2.5),Vector3(3.5,2.36,0.3),black)
		_sign(self,Vector3(0,1.95,-2.32),"PUBLIC   /   TRANSFER REGISTER",amber.albedo_color)
		_sign(self,Vector3(0,1.32,-2.32),"VESPER BROADCAST     /     18:56",Color.WHITE)
		for j in 3:
			F.box(self,Vector3(0,0.96-j*0.22,-2.33),Vector3(2.8,0.02,0.02),steel)
		for side in [-1,1]:
			_solid(Vector3(side*3.78,1.17,-4.84),Vector3(1.8,2.34,1.02),wood)
			for j in 5:
				F.box(self,Vector3(side*3.78,0.35+j*0.42,-4.31),Vector3(1.67,0.37,0.04),black)
				F.bevel(self,Vector3(side*3.78,0.35+j*0.42,-4.26),Vector3(0.34,0.07,0.07),steel)
		_workstation(Vector3(3.8,0,1.7))
		return
	_workstation(Vector3(-3.8,0,1.7))
	_station("phone",Vector3(-3.4,0,1.7),"Check phone")
	_station("board",Vector3(3.5,0,1.7),"Inspect transfer sheet")
	_workstation(Vector3(3.8,0,1.7))
	if mara:
		_archive()
	else:
		_gallery()
	_station("decision",decision_point,"Speak to Leon" if mara else "Speak to Inez")
	colleague = _person(LEON if mara else INEZ,decision_point + Vector3(0.38,0,-0.68),1.81 if mara else 1.67)
	colleague.rotation.y = -0.24
	nameplate = _sign(self,Vector3(0.85,2.05,-2.13),"LEON" if mara else "INEZ",Color.WHITE)
	_sign(self,Vector3(-3.4,1.58,1.7),"INBOX   /   %d" % session.mail().size(),blue.albedo_color)
	if stations.has("board"):
		_sign(self,Vector3(3.5,1.58,1.7),"TRANSFER   /   01",amber.albedo_color)


func _station(id: String, pos: Vector3, prompt: String) -> void:
	stations[id] = {"pos":pos,"prompt":prompt}


func closest(pos: Vector3) -> String:
	var best := FOCUS
	var selected := ""
	for id: String in stations:
		var distance := pos.distance_to(stations[id].pos)
		if distance < best and (id!="deck" or distance<1.54):
			best = distance
			selected = id
	return selected


func prompt(pos: Vector3) -> String:
	var id := closest(pos)
	if id=="door" and door_target>0:
		return "Booth 4    /    Try the deck"
	if id=="deck" and not session.authorized_press.is_empty():
		return "E    Listen to the dispatch tape"
	if not id.is_empty():
		return "E    " + stations[id].prompt
	if counsel:
		return "Public register ahead    /    My file on the left"
	if not session.authorized_press.is_empty():
		return "Booth 4    /    Use the deck behind Inez"
	return "Leon   /   Cart ahead    /    Phone on the left" if mara else "Inez   /   Press desk ahead    /    Phone on the left"


func _solid(pos: Vector3, size: Vector3, material: Material) -> void:
	F.box(self,pos,size,material)
	F.solid(self,pos,size)


func _sign(parent: Node3D, pos: Vector3, copy: String, color: Color) -> Label3D:
	var text := Label3D.new()
	text.text = copy
	text.font_size = 42
	text.pixel_size = 0.0035
	text.modulate = color
	text.outline_size = 5
	text.double_sided = false
	text.position = pos
	parent.add_child(text)
	return text


func _shell() -> void:
	_solid(Vector3(0,-0.12,0),Vector3(10,0.24,14),floor_mat)
	_solid(Vector3(0,3.4,0),Vector3(10,0.2,14),black)
	for side in [-1,1]:
		_solid(Vector3(side*5,1.65,0),Vector3(0.2,3.3,14),wall)
		_solid(Vector3(0,1.65,side*7),Vector3(10,3.3,0.2),wall)
		F.box(self,Vector3(side*4.87,0.13,0),Vector3(0.07,0.26,14),black)
		for z in [-5,0,5]:
			F.box(self,Vector3(side*2.6,3.24,z),Vector3(0.43,0.08,3.4),white)
			F.box(self,Vector3(side*4.81,2.88,z),Vector3(0.12,0.12,4.9),steel)
	for z in [-4,2]:
		var light := OmniLight3D.new()
		add_child(light)
		light.position = Vector3(0,2.85,z)
		light.omni_range = 8.5
		light.light_energy = 1.72
		light.light_color = Color("ffe3ba") if z < 0 else Color("c4e6ff")
	_sign(self,Vector3(0,2.68,-6.87),"VESPER    /    TRANSFER  01" if mara else ("LEGAL   /   RECORDS" if counsel else "BOOTH   04"),Color.WHITE)
	F.box(self,Vector3(0,1.8,6.85),Vector3(6,2.2,0.15),wood)
	for i in 8:
		var strip := Vector3(0,3.26,-6.5+i*1.86)
		F.box(self,strip,Vector3(9.7,0.04,0.05),steel)
	for side in [-1,1]:
		for j in 7:
			var panel := Vector3(side*4.84,1.65,-5.9+j*1.92)
			F.box(self,panel,Vector3(0.08,2.7,1.88),wood if j==4 else wall)
			F.box(self,panel+Vector3(0,0,0.94),Vector3(0.12,2.8,0.025),black)
		for z in [-4,1,5]:
			F.box(self,Vector3(side*4.71,2.79,z),Vector3(0.08,0.07,2.4),amber)
	# Soft contact under the fixtures. A single shadowed key models the faces.
	var key := SpotLight3D.new()
	add_child(key)
	key.position = Vector3(-1.1,3.04,0.65)
	key.look_at(Vector3(0.66,1.15,-2.16))
	key.spot_angle = 43
	key.spot_range = 6.8
	key.shadow_enabled = true
	key.light_color = Color("fff0d3")
	key.light_energy = 1.15


func _contact(pos: Vector3, size: Vector2) -> void:
	var plane := PlaneMesh.new()
	plane.size = size
	F.place(self,plane,pos+Vector3.UP*0.008,shade).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _workstation(pos: Vector3) -> void:
	_contact(pos,Vector2(3.8,2.9))
	F.solid(self,pos+Vector3.UP*0.4,Vector3(1.65,0.8,1.15))
	for side in [-1,1]:
		F.box(self,pos+Vector3(side*0.76,0.4,0),Vector3(0.085,0.8,1.12),steel)
	F.box(self,pos+Vector3(0,0.48,-0.42),Vector3(1.48,0.59,0.06),black)
	F.box(self,pos+Vector3(0.48,0.52,0.03),Vector3(0.46,0.54,0.72),black)
	for y in [0.36,0.53,0.7]:
		F.box(self,pos+Vector3(0.48,y,0.4),Vector3(0.22,0.025,0.04),steel)
	F.bevel(self,pos+Vector3.UP*0.82,Vector3(1.78,0.06,1.3),wood)
	F.box(self,pos+Vector3(0,1.16,-0.32),Vector3(1.24,0.6,0.08),black)
	F.box(self,pos+Vector3(0,1.16,-0.27),Vector3(1.15,0.51,0.02),F.finish("28454f",0,0.45))
	var meters: Array[Transform3D] = []
	for i in 46:
		var size := Vector3(0.012,0.05+0.18*absf(sin(i*5.42)*cos(i*0.17)),0.01)
		meters.append(Transform3D(Basis.from_scale(size),pos+Vector3(-0.5+i*0.022,1.16,-0.25)))
	F.batch(self,meters,blue)
	_sign(self,pos+Vector3(0,1.36,-0.24),"VESPER     /     AUDIO" if mara else ("LEGAL   /   CASE FILE" if counsel else "PRESS     /     NEWSWIRE"),Color.WHITE)
	F.pillar(self,pos+Vector3(-0.65,0.93,0.28),0.041,0.052,0.15,paper)
	F.pillar(self,pos+Vector3(-0.65,1.01,0.28),0.04,0.04,0.004,black)
	F.box(self,pos+Vector3(-0.2,0.87,0.17),Vector3(0.62,0.03,0.21),steel)
	for i in 3:
		var sheet := F.box(self,pos+Vector3(0.49,0.86+i*0.004,0.23),Vector3(0.22,0.004,0.31),paper)
		sheet.rotation.y = 0.15*i
	if pos.x < 0 and not counsel:
		F.bevel(self,pos+Vector3(0.24,0.88,0.31),Vector3(0.12,0.03,0.21),black)
		F.box(self,pos+Vector3(0.24,0.9,0.31),Vector3(0.1,0.01,0.18),blue if not session.mail().is_empty() else steel)


func _archive() -> void:
	var sleeves: Array[Transform3D] = []
	var stripes: Array[Transform3D] = []
	var labels: Array[Transform3D] = []
	for side in [-1,1]:
		for row in 3:
			var origin := Vector3(side*3.75,0,-5.4+row*1.95)
			_contact(origin,Vector2(3.6,2.9))
			_solid(origin+Vector3.UP*1.18,Vector3(1.85,2.36,1.54),black)
			for level in 5:
				var shelf := origin + Vector3(0,0.12+level*0.46,0.79)
				F.box(self,shelf,Vector3(1.86,0.04,0.16),steel)
				for reel in 10:
					var p := shelf + Vector3(-0.78+reel*0.17,0.21,0)
					sleeves.append(Transform3D(Basis.from_scale(Vector3(0.15,0.36,0.13)),p))
					var y := 0.08 if reel%3==0 else -0.08
					stripes.append(Transform3D(Basis.from_scale(Vector3(0.14,0.04,0.005)),p+Vector3(0,y,0.07)))
					labels.append(Transform3D(Basis.from_scale(Vector3(0.09,0.02,0.005)),p+Vector3(0,y-0.055,0.07)))
			_sign(self,origin+Vector3(0,2.51,0.9),"%d%s   /   SOUND" % [5+row,"A" if side<0 else "B"],Color.WHITE)
	F.batch(self,sleeves,paper)
	F.batch(self,stripes,F.finish("9b3825"))
	F.batch(self,labels,black)
	for side in [-1,1]:
		for z in [-5.4,-3.45,-1.5]:
			for y in [0.4,1.2,2.0]:
				F.box(self,Vector3(side*2.81,y,z),Vector3(0.025,0.12,1.32),steel)
	trolley = Node3D.new()
	add_child(trolley)
	trolley.position = Vector3(-0.76,0,-2.1)
	_contact(trolley.position,Vector2(2.6,1.8))
	F.solid(self,trolley.position+Vector3.UP*0.54,Vector3(1.36,1.08,0.94))
	for side in [-1,1]:
		for end in [-1,1]:
			var leg := Vector3(side*0.6,0.52,end*0.39)
			F.box(trolley,leg,Vector3(0.05,0.97,0.05),steel)
			var wheel := F.pillar(trolley,Vector3(leg.x,0.1,leg.z),0.1,0.1,0.08,black)
			wheel.rotation.z = PI/2
			F.box(wheel,Vector3(0,0.042,0),Vector3(0.18,0.009,0.024),steel)
			wheels.append(wheel)
	for height in [0.22,0.95]:
		F.bevel(trolley,Vector3.UP*height,Vector3(1.37,0.055,0.92),steel)
		for j in 4:
			F.box(trolley,Vector3(-0.45+j*0.3,height+0.16,0),Vector3(0.27,0.27,0.65),paper)
	_sign(trolley,Vector3(0,0.65,0.48),"LAST CART   /   18:46",Color.WHITE)
	F.pillar(trolley,Vector3(0,1.18,0.4),0.025,0.025,1.42,steel).rotation.z = PI/2
	if session.knows("mara","cut"):
		stations.erase("board")
		_station("index",Vector3(3.5,0,1.7),"Compare dispatch indexes")
		_sign(self,Vector3(3.8,1.88,1.7),"INDEX   /   TWO COPIES",amber.albedo_color)
	if session.knows("mara","shelf"):
		_station("shelf",Vector3(3.6,0,-2.75),"Locate 6B")
		_sign(self,Vector3(3.6,1.44,-2.59),"6B    /    DISPATCH",amber.albedo_color)
	_deck(Vector3(0,0,-5.8))


func _gallery() -> void:
	for side in [-1,1]:
		_solid(Vector3(side*3.1,1.65,-3.65),Vector3(3.8,3.3,0.25),wood)
	_solid(Vector3(0,2.88,-3.65),Vector3(2.4,0.84,0.25),black)
	door = AnimatableBody3D.new()
	door.position = Vector3(0,0,-3.65)
	door.sync_to_physics = false
	add_child(door)
	F.box(door,Vector3.UP*1.21,Vector3(2.38,2.42,0.13),black)
	F.bevel(door,Vector3(-0.96,1.08,0.12),Vector3(0.06,0.42,0.085),steel)
	F.box(door,Vector3(0,0.12,0.08),Vector3(2.29,0.05,0.02),amber)
	for side in [-1,1]:
		F.box(self,Vector3(side*1.26,1.62,-3.48),Vector3(0.13,3.24,0.1),steel)
		F.box(self,Vector3(side*3.28,1.78,-3.48),Vector3(2.62,1.56,0.08),black)
		_sign(self,Vector3(side*3.28,2.25,-3.42),"VESPER   /   NEWSROOM" if side<0 else "ACCESS   /   PRESS",Color.WHITE)
		for i in 3:
			F.box(self,Vector3(side*3.28,1.96-0.27*i,-3.41),Vector3(1.96-0.25*i,0.05,0.04),blue if i==0 else steel)
	F.solid(door,Vector3.UP*1.21,Vector3(2.38,2.42,0.13))
	_sign(door,Vector3(0,1.56,0.08),"LISTENING   /   04",Color.WHITE)
	_station("door",Vector3(0,0,-3.65),"Slide booth door")
	_deck(Vector3(0,0,-5.95))
	_station("deck",Vector3(0,0,-5.85),"Inspect player")
	if session.transfer == "host":
		witness = _person(MARA,Vector3(-1.8,0,-5.35),1.73)
		witness.rotation.y = 0.7
		witness.attentive = true
		witness.aim = Vector3(0,1.5,-5.0)
		_sign(self,Vector3(-1.8,2.08,-5.35),"MARA VALE",Color.WHITE)
	_sign(self,Vector3(0,2.65,-3.45),"PRESS   /   18:51",Color.WHITE)


func _person(source: PackedScene, pos: Vector3, height: float) -> Staff:
	var model := Staff.new()
	add_child(model)
	model.position = pos
	model.setup(source,height)
	_contact(pos,Vector2(1.4,0.94))
	F.solid(self,pos+Vector3.UP*0.85,Vector3(0.64,1.7,0.5))
	return model


func _deck(pos: Vector3) -> void:
	deck = Node3D.new()
	add_child(deck)
	deck.position = pos
	_solid(pos+Vector3.UP*0.42,Vector3(2.5,0.84,1.15),black)
	F.bevel(deck,Vector3.UP*0.89,Vector3(2.55,0.1,1.25),wood)
	F.bevel(deck,Vector3(0,1.33,-0.2),Vector3(1.5,0.79,0.31),steel)
	for side in [-1,1]:
		var reel := Node3D.new()
		deck.add_child(reel)
		reel.position = Vector3(side*0.41,1.42,-0.012)
		F.pillar(reel,Vector3.ZERO,0.265,0.265,0.056,black).rotation.x = PI/2
		for i in 3:
			var spoke := F.box(reel,Vector3(0,0,0.04),Vector3(0.49,0.046,0.02),steel)
			spoke.rotation.z = i*PI/3
		reels.append(reel)
	for i in 8:
		F.box(deck,Vector3(-0.49+i*0.14,1.01,0.36),Vector3(0.09,0.065,0.12),blue if i==0 else paper)
	for side in [-1,1]:
		F.pillar(deck,Vector3(side*0.21,1.19,0.065),0.045,0.045,0.083,steel).rotation.x=PI/2
		var ribbon := F.box(deck,Vector3(side*0.32,1.26,0.067),Vector3(0.34,0.014,0.011),black)
		ribbon.rotation.z = side*0.57
	F.box(deck,Vector3(0,1.16,0.067),Vector3(0.4,0.016,0.01),black)
	F.box(deck,Vector3(0,1.16,0.075),Vector3(0.018,0.038,0.005),white)
	lamp = OmniLight3D.new()
	deck.add_child(lamp)
	lamp.position = Vector3(0,1.54,0.42)
	lamp.omni_range = 2.6
	lamp.light_color = Color("ffcb74")
	lamp.light_energy = 0.0


func _physics_process(delta: float) -> void:
	if colleague:
		colleague.aim = face_target
		colleague.attentive = face_target.distance_to(colleague.position) < 3.8
	if door:
		door.position.x = move_toward(door.position.x,door_target,delta*2.6)
	if playback:
		for reel in reels:
			reel.rotation.z -= delta*3.5


func open_door() -> void:
	door_target = 2.48
	if not session.authorized_press.is_empty():
		lamp.light_energy = 0.6


func roll_cart(t: float) -> void:
	for wheel in wheels:
		wheel.rotation.x = -26.0*t


func show_transfer() -> void:
	if session.transfer=="seal":
		F.box(trolley,Vector3(-0.45,1.115,0.34),Vector3(0.24,0.025,0.02),amber)
	elif session.transfer=="file":
		F.box(self,Vector3(3.8,1.16,1.43),Vector3(0.6,0.34,0.04),paper)
	elif session.transfer=="hold":
		_sign(trolley,Vector3(0,1.53,0.4),"RECOUNT",amber.albedo_color)


func play_reel() -> void:
	if session.knows("nia","recording"):
		playback = true
		lamp.light_energy = 2.4
