extends StaticBody3D
const F := preload("res://scripts/world/forms.gd")
const Film := preload("res://scripts/ui/field_film.gd")
var dark := F.finish("20242b",0.24)
var brass := F.finish("c58a4c",0.46)
var linen := F.finish("d3c19e")
var lit := F.finish("ffdca1",0.0,1.2)
var wood: Material
var area := ""
var desks := {}
const Staff := preload("res://scripts/player/staff.gd")
var worker: Staff
var wait_at_desk := 2.0
var destination := -0.6
var side_of_counter := 1.0

func _solid(at: Vector3, size: Vector3, mat: Material) -> void:
	F.box(self,at,size,mat)
	F.solid(self,at,size)

func _photo(at: Vector3, index: int, width: float, rot := 0.0) -> void:
	var card := Sprite3D.new()
	add_child(card)
	card.texture = Film.panel(index)
	card.position = at
	card.pixel_size = width/card.texture.get_width()
	card.rotation.y = rot
	card.modulate = Color("d5c5b3")

func _label(at: Vector3, words: String, rot := 0.0) -> void:
	var plaque := Label3D.new()
	add_child(plaque)
	plaque.position = at
	plaque.rotation.y = rot
	plaque.text = words
	plaque.font_size = 48
	plaque.pixel_size = 0.00165
	plaque.modulate = Color("ffe3ad")
	plaque.outline_size = 4

func build(state: RefCounted, finishes: RefCounted) -> void:
	area = state.area
	wood = finishes.timber
	if area=="roof":
		_roof(state)
		return
	var plaster: Material = finishes.concrete.duplicate()
	plaster.set_shader_parameter("tint",Vector3(0.62,0.48,0.38) if area=="home" else Vector3(0.34,0.5,0.57))
	_solid(Vector3(0,-0.13,0),Vector3(10,0.26,14),wood if area=="home" else finishes.paving)
	_solid(Vector3(0,3.65,0),Vector3(10,0.2,14),dark)
	for side in [-1,1]:
		_solid(Vector3(4.95*side,1.8,0),Vector3(0.16,3.6,14),plaster)
		_solid(Vector3(0,1.8,6.86*side),Vector3(10,3.6,0.18),dark)
		for z in [-4.4,-1.6,1.2,4.0]:
			F.box(self,Vector3(side*4.79,1.8,z),Vector3(0.12,3.5,0.09),wood)
		for z in [-3,2]:
			var light := OmniLight3D.new()
			add_child(light)
			light.position = Vector3(side*2.45,2.83,z)
			light.omni_range = 6
			light.light_color = Color("ffcc8e" if side<0 else "ffd7b4" if area=="home" else "acd2ff")
			light.light_energy = 1.15
			F.pillar(self,light.position+Vector3.UP*0.42,0.29,0.17,0.25,lit)
			F.pillar(self,light.position+Vector3.UP*0.61,0.014,0.014,0.2,brass)
	_photo(Vector3(0,1.86,-6.71),23 if area=="studio" else (20 if area=="home" else 21 if area=="roof" else 22),5.85)
	for x in [-3,-1,1,3]:
		F.box(self,Vector3(x,1.82,-6.62),Vector3(0.07,3.58,0.16),wood)
	for j in 2:
		F.box(self,Vector3(0,3.46-j*0.057,-6.47),Vector3(6,0.027,0.23),wood)
	for id: String in state.sites:
		var p: Vector3 = state.sites[id].at
		if absf(p.x)>3.0: _desk(id,p,state.sites[id].title)
		elif p.z>5.0:
			F.box(self,Vector3(p.x,1.18,6.66),Vector3(1.54,2.36,0.12),wood)
			F.box(self,Vector3(p.x+0.5,1.08,6.55),Vector3(0.05,0.3,0.09),brass)
			_label(Vector3(p.x,1.72,6.54),state.sites[id].title,PI)
		else: _desk(id,p,state.sites[id].title)
	_dress()
	if area in ["hall","return","studio"]:
		side_of_counter = -1 if area=="hall" else 1
		worker = Staff.new()
		add_child(worker)
		worker.position = Vector3(side_of_counter*4.385,0,2)
		worker.rotation.y = -side_of_counter*PI/2
		worker.setup(preload("res://assets/characters/leon.glb") if area=="hall" else preload("res://assets/characters/inez.glb"),1.78 if area=="hall" else 1.62,true)
		F.solid(self,Vector3(side_of_counter*4.42,0.78,0.7),Vector3(0.68,1.56,3.72))
	if area=="home":
		_photo(Vector3(-4.7,1.89,2.0),16,1.62,PI/2)
		_photo(Vector3(-4.7,1.89,-3.3),2,1.62,PI/2)
		_photo(Vector3(4.7,1.89,-0.6),5,1.62,-PI/2)
		for j in 4:
			_photo(Vector3(4.68,1.73+0.55*(j/2),-3.77+0.94*(j%2)),[8,9,6,13][j],0.89,-PI/2)
		F.box(self,Vector3(0,0.012,0),Vector3(4.6,0.018,5.5),F.finish("653936"))
		for side in [-1,1]:
			F.box(self,Vector3(2.2*side,0.023,0),Vector3(0.045,0.003,5.36),brass)
		F.box(self,Vector3(0,0.002,-4.58),Vector3(4.5,0.035,2.35),dark)
		for side in [-1,1]:
			var sofa := Vector3(side*1.73,0,-4.55)
			var velvet := F.finish("633425")
			_solid(sofa+Vector3.UP*0.25,Vector3(0.84,0.48,2.17),velvet)
			F.bevel(self,sofa+Vector3(side*0.37,0.66,0),Vector3(0.24,0.68,2.15),velvet,0.08)
			for j in 3:
				F.bevel(self,sofa+Vector3(0,0.5,j*0.7-0.7),Vector3(0.75,0.16,0.68),velvet,0.065)
		for i in 2:
			F.pillar(self,Vector3(-3.69,0.92,2.0+i*0.07),0.038,0.038,0.014,brass)
			F.box(self,Vector3(-3.61,0.92,2.0+i*0.07),Vector3(0.147,0.012,0.022),brass)

func _desk(id: String,p: Vector3,title: String) -> void:
	var table := Node3D.new()
	add_child(table)
	desks[id] = table
	table.position = p
	table.rotation.y = -signf(p.x)*PI/2 if absf(p.x)>3 else 0
	F.solid(self,p+Vector3.UP*0.42,Vector3(0.86,0.84,1.74) if absf(p.x)>3 else Vector3(1.74,0.84,0.86))
	var counter := dark if area in ["studio","records"] else wood
	F.bevel(table,Vector3.UP*0.85,Vector3(1.8,0.065,0.91),counter)
	if area=="records" or id in ["officials","inquiry","keys"]:
		F.box(table,Vector3.UP*0.44,Vector3(1.46,0.85,0.78),wood)
		for j in 3:
			F.box(table,Vector3(0,0.18+j*0.25,0.405),Vector3(1.43,0.23,0.05),dark)
			F.box(table,Vector3(0,0.2+j*0.25,0.449),Vector3(0.34,0.03,0.048),brass)
	if id in ["offer","witness","reserve","nia","fallback"]:
		var base := F.bevel(table,Vector3(0,0.963,0),Vector3(0.26,0.13,0.23),dark)
		base.rotation.x = 0.21
		F.bevel(base,Vector3(0,0.089,-0.08),Vector3(0.31,0.056,0.068),brass)
		for i in 9:
			F.box(base,Vector3(-0.05+0.05*(i%3),0.07,i/3*0.031),Vector3(0.032,0.009,0.02),linen)
	elif id in ["test","authorization","book","broadcast","receipt","appeal"]:
		F.box(table,Vector3(0,1.17,-0.27),Vector3(0.83,0.54,0.056),dark)
		F.box(table,Vector3(0,1.17,-0.239),Vector3(0.774,0.489,0.012),F.finish("1e373a",0,0.32))
		for row in 8:
			F.box(table,Vector3(-0.064,1.33-row*0.046,-0.22),Vector3(0.39+sin(row)*0.15,0.008,0.009),lit)
		F.box(table,Vector3(0.06,0.898,0.135),Vector3(0.48,0.025,0.14),dark)
	for side in [-1,1]:
		F.box(table,Vector3(side*0.77,0.42,0),Vector3(0.08,0.84,0.78),dark)
	F.box(table,Vector3(0,0.6,0.2),Vector3(1.55,0.42,0.08),dark)
	for i in 4:
		var page := F.box(table,Vector3(-0.33,0.889+i*0.005,0.08),Vector3(0.24,0.004,0.32),linen)
		page.rotation.y = i*0.08
		if i==3:
			for k in 9:
				F.box(page,Vector3(0,0.003,0.12-0.025*k),Vector3(0.16,0.001,0.006),dark)
	if id=="phone":
		F.bevel(table,Vector3.UP*0.91,Vector3(0.11,0.025,0.217),dark)
		F.box(table,Vector3.UP*0.924,Vector3(0.095,0.003,0.17),lit)
	else:
		for i in 5:
			F.box(table,Vector3(0.37+i*0.073,1.02,-0.14),Vector3(0.066,0.28,0.23),dark if i%2 else brass)
	_label(p+Vector3.UP*1.51,title,table.rotation.y)


func _dress() -> void:
	match area:
		"hall":
			_label(Vector3(-4.59,2.41,0),"STAFF    /    TEA ROOM",PI/2)
			_label(Vector3(4.59,2.41,0),"VISITOR RECEPTION",-PI/2)
			for i in 4:
				F.pillar(desks.family,Vector3(0.28+i*0.13,0.96,0.22),0.041,0.052,0.14,linen)
			F.pillar(desks.family,Vector3(-0.4,1.12,-0.17),0.15,0.16,0.47,finishing())
			F.pillar(desks.family,Vector3(-0.4,1.37,-0.17),0.16,0.08,0.04,dark)
			_photo(Vector3(-4.7,1.81,-0.65),4,1.5,PI/2)
			_photo(Vector3(4.7,1.83,2.0),5,1.46,-PI/2)
		"records":
			_photo(Vector3(-4.66,1.89,2),6,1.58,PI/2)
			_photo(Vector3(4.66,1.89,-0.6),2,1.58,-PI/2)
			for side in [-1,1]:
				for j in 4:
					var p := Vector3(side*3.75,0.33+j*0.59,5.96)
					_solid(p,Vector3(1.79,0.57,0.84),dark)
					F.box(self,p+Vector3(0,0,-0.43),Vector3(0.4,0.08,0.05),brass)
		"studio":
			_label(Vector3(0,2.96,-6.53),"VESPER    /    STUDIO   2",0)
			_photo(Vector3(-4.59,1.96,2),13,2.2,PI/2)
			_photo(Vector3(4.59,1.96,-0.6),9,2.2,-PI/2)
			for side in [-1,1]:
				for j in 28:
					F.box(self,Vector3(side*4.76,1.71,-4.9+j*0.36),Vector3(0.093,3.1,0.152),dark)
				var p := Vector3(2.5*side,0,5.2)
				F.solid(self,p+Vector3.UP*0.87,Vector3(0.46,1.74,0.46))
				F.pillar(self,p+Vector3.UP*0.76,0.058,0.04,1.52,brass)
				F.bevel(self,p+Vector3.UP*1.54,Vector3(0.36,0.35,0.55),dark)
				F.pillar(self,p+Vector3(0,1.54,-0.34),0.14,0.098,0.22,dark).rotation.x = PI/2
				F.box(self,p+Vector3.UP*1.74,Vector3(0.09,0.025,0.08),F.finish("ff4120",0,1.0))
			for i in 12:
				var x := 0.053*i-0.31
				F.box(desks.broadcast,Vector3(x,0.92,0.22),Vector3(0.022,0.013,0.34),dark)
				F.box(desks.broadcast,Vector3(x,0.945,0.18+0.11*sin(i)),Vector3(0.04,0.04,0.075),lit if i%4==0 else linen)

func finishing() -> Material:
	return F.finish("b1a69b",0.73)


func _roof(state: RefCounted) -> void:
	for id: String in state.sites:
		var at: Vector3 = state.sites[id].at
		if absf(at.x)>3:
			var sign_x := signf(at.x)
			var bay := Node3D.new()
			add_child(bay)
			bay.position = at
			bay.rotation.y = -sign_x*PI/2
			F.solid(self,at+Vector3.UP*0.85,Vector3(0.4,1.7,1.18))
			for x in [-0.44,0.44]:
				F.box(bay,Vector3(x,0.82,0),Vector3(0.066,1.64,0.066),brass)
			F.bevel(bay,Vector3.UP*1.31,Vector3(1.15,0.78,0.19),dark)
			F.box(bay,Vector3(0,1.64,0.11),Vector3(1.04,0.014,0.03),lit)
			F.box(bay,Vector3(0,0.94,0.18),Vector3(1.08,0.05,0.31),brass)
			if id in ["ruth","record"]:
				for j in 8:
					F.box(bay,Vector3(-0.36+j*0.09,1.24,0.115),Vector3(0.04,0.04+0.16*absf(sin(2.6*j)),0.03),lit)
			else:
				F.box(bay,Vector3(0,1.21,0.11),Vector3(0.22,0.278,0.01),linen)
				for i in 7:
					F.box(bay,Vector3(0,1.27-i*0.02,0.12),Vector3(0.16,0.007,0.01),dark)
			_label(at+Vector3(-sign_x*0.15,1.51,0),{"ruth":"SERVICE PHONE","record":"STUDIO LINK","trace":"FERRY LOG","bookings":"APPOINTMENTS","celia":"SEALED MAIL","joint":"OBJECTIONS"}[id],bay.rotation.y)
		else:
			var panel := F.bevel(self,at+Vector3.UP*1.25,Vector3(0.89,0.64,0.54),dark)
			_label(at+Vector3(0,1.32,0.28 if id=="cut" else -0.28),"TRANSMITTER" if id=="cut" else "ALARM",0 if id=="cut" else PI)
			F.box(panel,Vector3(0,-0.12,0.29 if id=="cut" else -0.29),Vector3(0.37,0.07,0.05),lit)
			if id=="warn":
				_solid(at+Vector3.UP*0.49,Vector3(0.32,0.98,0.32),dark)
	for side in [-1,1]:
		var lamp := OmniLight3D.new()
		add_child(lamp)
		lamp.position = Vector3(side*2.7,2.5,0)
		lamp.light_color = Color("a8c4ec" if side<0 else "e6b66d")
		lamp.light_energy = 1.76
		lamp.omni_range = 7


func attend(eye: Vector3, delta: float) -> void:
	if not worker: return
	worker.attentive = eye.distance_to(worker.position+Vector3.UP*1.58)<2.22
	worker.aim = eye
	var shift := destination-worker.position.z
	if absf(shift)<0.02:
		destination = 2.0 if destination<0 else -0.6
		wait_at_desk = 3.6 if destination<0 else 5.1
	wait_at_desk = maxf(0,wait_at_desk-delta)
	var walk := wait_at_desk==0.0 and not worker.attentive
	var heading := (PI if shift<0 else 0.0) if walk else -side_of_counter*PI/2
	worker.rotation.y = rotate_toward(worker.rotation.y,heading,delta*3.45)
	var speed := 0.78 if walk and cos(heading-worker.rotation.y)>0.94 else 0.0
	worker.stride = move_toward(worker.stride,speed/0.78,delta*6)
	var old := worker.position.z
	worker.position.z = move_toward(old,destination,speed*delta)
	worker.foot_phase += absf(worker.position.z-old)*TAU/0.98
