extends Node3D
## Seven rings and the waterfront. Buildings share geometry but each block has a
## facade family, bay spacing, floor height and stable occupancy pattern.
const F := preload("res://scripts/world/forms.gd")
const FACADE := preload("res://assets/shaders/facade.gdshader")
var rng := RandomNumberGenerator.new()
var blocks: Array[Transform3D] = []
var details: Array[Transform3D] = []
var stone: Array[Transform3D] = []
var profiles: Array[Color] = []


func _ready() -> void:
	rng.seed = 91073
	for layer in 7:
		var radius: float = [58,108,161,230,318,442,603][layer]
		var count := int(TAU*radius/31)
		for i in count:
			var a := TAU*(i+0.3*(layer%2))/count
			var dir := Vector3(sin(a),0,-cos(a))
			if layer==0 and dir.z < -0.60:
				continue
			var loc := dir*(radius+rng.randf_range(-8,8))
			var family := rng.randi_range(0,3)
			var height := rng.randf_range(21,58)
			if layer>=1:
				height = rng.randf_range(23,78)+rng.randf_range(0,layer*9)
			if family==0 and layer in [2,3]:
				height += rng.randf_range(12,27)
			if dir.z<0 and absf(dir.x-0.244)<0.118:
				height = minf(height,49+radius*0.054)
			if dir.z<0 and absf(dir.x+0.43)<0.13:
				height = minf(height,37+radius*0.159)
			if layer==1 and dir.z< -0.6:
				height = minf(height,49.0)
			var w := rng.randf_range(13,24)
			_building(loc,w,rng.randf_range(13,23),height,rng.randf_range(-0.39,0.39),family,layer)
	# Carefully spaced landmarks leave the tower and western sun unobstructed.
	_building(Vector3(-49,0,-68),17,19,47,0.16,1,0)
	_building(Vector3(53,0,-76),19,16,68,-0.31,0,0)
	_building(Vector3(-17,0,-112),21,17,57,0.04,3,1)
	_building(Vector3(0,0,-136),13,18,69,-0.12,0,1)
	_building(Vector3(-51,0,-151),17,17,73,0.20,0,1)
	_building(Vector3(68,0,-139),15,20,61,-0.28,2,1)
	_building(Vector3(-30,0,-59),14,14,48,-0.17,1,0)
	_building(Vector3(24,0,-64),19,12,41,0.13,2,0)
	_building(Vector3(8,0,-73),11,15,44,-0.18,1,0)
	_building(Vector3(-94,0,-219),13,17,84,0.23,2,2)
	_building(Vector3(-23,0,-203),13,23,97,-0.32,2,2)
	_building(Vector3(19,0,-165),14,19,94,-0.31,3,2)
	var shader := F.shaded(FACADE)
	shader.set_shader_parameter("masonry",preload("res://assets/materials/terrace/brushed_concrete_03_diff_1k.jpg"))
	var batch := F.batch(self,blocks,shader)
	var mesh := batch.multimesh
	mesh.instance_count = 0
	mesh.use_custom_data = true
	mesh.instance_count = blocks.size()
	for i in blocks.size():
		mesh.set_instance_transform(i,blocks[i])
		mesh.set_instance_custom_data(i,profiles[i])
	F.batch(self,details,F.finish("404447",0.48))
	F.batch(self,stone,F.finish("a09c90",0.13))


func _building(base: Vector3, w: float, d: float, h: float, yaw: float, family: int, layer: int) -> void:
	var pitch: float = [3.88,3.42,3.03,3.56][family]
	var bay: float = [1.48,2.33,2.59,1.96][family]
	w = roundf(w/bay)*bay
	d = roundf(d/bay)*bay
	h = roundf(h/pitch)*pitch
	var floor_base := base+Vector3.DOWN*49
	var top := floor_base+Vector3.UP*h
	var basis := Basis(Vector3.UP,yaw)
	var form := Vector3(w,h,d)
	var seed := rng.randf_range(0,800)
	var profile := Color(family,seed,pitch,bay)
	blocks.append(Transform3D(basis.scaled_local(form),floor_base+Vector3.UP*h*0.5))
	profiles.append(profile)
	if layer>4:
		return
	var rim := Vector3(w+0.26,0.42,d+0.26)
	details.append(Transform3D(basis.scaled_local(rim),top))
	if family==0 and layer<4:
		var size := Vector3(w*0.72,pitch*2,d*0.73)
		blocks.append(Transform3D(basis.scaled_local(size),top+Vector3.UP*pitch))
		profiles.append(profile)
		top.y += 2*pitch
		w = size.x
		d = size.z
	elif family==2 and layer<=2:
		for floor_id in range(2,int(h/pitch),2):
			var ledge := Vector3(w*0.88,0.22,d+2.0)
			stone.append(Transform3D(basis.scaled_local(ledge),floor_base+Vector3.UP*(floor_id*pitch)))
	if layer<=2 and family in [0,1]:
		for j in range(0,int(form.x/bay)+1,2):
			var pos := Vector3(j*bay-form.x/2,h/2,signf(-base.z)*d/2)
			var edge := Vector3(0.14 if family==0 else 0.34,h,0.54)
			stone.append(Transform3D(basis.scaled_local(edge),floor_base+basis*pos))
	var machine := Vector3(w*rng.randf_range(0.25,0.55),rng.randf_range(1.7,3.12),d*0.44)
	stone.append(Transform3D(basis.scaled_local(machine),top+Vector3.UP*machine.y*0.5))
	if layer<=2:
		# Roof parapet and perimeter equipment screen. Model visible service
		# roofs in the near district, collapse them into the rim further out.
		for k in [-1,1]:
			for edge in [Vector3(w*0.49*k,0.53,0),Vector3(0,0.53,d*0.49*k)]:
				var size := Vector3(0.14,0.87,d) if edge.x!=0 else Vector3(w,0.87,0.14)
				stone.append(Transform3D(basis.scaled_local(size),top+basis*edge))
			var rail := Vector3(0,machine.y+0.42,k*machine.z*0.47)
			details.append(Transform3D(basis.scaled_local(Vector3(machine.x,0.083,0.087)),top+basis*rail))
			for j in 5:
				var support := rail+Vector3((j*0.25-0.5)*machine.x,-0.21,0)
				details.append(Transform3D(basis.scaled_local(Vector3(0.075,0.5,0.075)),top+basis*support))
		for j in 5:
			var vent := Vector3(0,0.44+0.23*j,signf(-base.z)*(machine.z*0.5+0.06))
			details.append(Transform3D(basis.scaled_local(Vector3(machine.x*0.81,0.132,0.21)),top+basis*vent))
		if family==3 or family==1:
			for j in range(1,int(h/pitch)):
				var floorline := floor_base+Vector3.UP*j*pitch
				var strip := Transform3D(basis.scaled_local(Vector3(w+0.23,0.161,d+0.53)),floorline)
				details.append(strip)
	if layer<=3:
		for j in rng.randi_range(2,5):
			var p := top+basis*Vector3(w*0.355,0.69,d*(0.32-j*0.155))
			stone.append(Transform3D(basis.scaled_local(Vector3(2.21,1.42,1.91)),p))
			details.append(Transform3D(basis.scaled_local(Vector3(2.27,0.62,1.96)),p))
			details.append(Transform3D(basis.scaled_local(Vector3(1.37,0.23,1.32)),p+Vector3.UP*0.77))
		if rng.randf()<0.62:
			var p := top+basis*Vector3(-w*0.33,4.5,-d*0.26)
			details.append(Transform3D(basis.scaled_local(Vector3(0.12,9,0.12)),p))
			for k in 3:
				details.append(Transform3D(basis.scaled_local(Vector3(1.8,0.12,0.11)),p+Vector3.UP*(2+k*0.61)))
