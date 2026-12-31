extends Node3D
## The escape equipment is present before the confrontation. Both routes have
## a visible platform one storey below the edge and an independent control.
const Staff := preload("res://scripts/player/staff.gd")
const F := preload("res://scripts/world/forms.gd")
const Story := preload("res://scripts/architect/finale.gd")
const Session := preload("res://scripts/architect/archive_operation.gd")
const STEP := 4.6
var session: Session
var lines: Array[String]
var speaker := ""
var credits := false
var reveal := false
var platform := Node3D.new()
var actors := Node3D.new()
var figure
var original_yaw: float
var original_color: Color
var original_ambient: float
var key := OmniLight3D.new()
var sky_material: ShaderMaterial
var beacon: StandardMaterial3D
var camera: Camera3D
var sky: Environment
var sun: DirectionalLight3D
var exposure: float
var sunlight: float
var edge := Vector3(0,0,-7.2)
var access_panel: Node3D
var access_lamp: StandardMaterial3D
var access_text: Label3D


func setup(s: Session, player: CharacterBody3D, view: Camera3D, world: Node3D) -> void:
	session = s
	camera = view
	figure = player.get_node("Figure")
	sky = world.environment
	sun = world.sunlight
	exposure = sky.tonemap_exposure
	original_yaw = figure.rotation.y
	original_ambient = sky.ambient_light_energy
	original_color = sun.light_color
	sky_material = sky.sky.sky_material
	sky_material.set_shader_parameter("night",1.0)
	sun.light_color = Color("a1bdff")
	sky.ambient_light_energy = 0.82
	add_child(key)
	key.position = Vector3(0,2.6,-5.65)
	key.light_color = Color("ffe2bf")
	key.omni_range = 5.3
	key.light_energy = 1.4
	sunlight = sun.light_energy
	add_child(platform)
	add_child(actors)
	platform.position = Vector3(0,-3.4,-8.65)
	access_panel = Node3D.new()
	add_child(access_panel)
	access_panel.position = Vector3(1.3,1.23,-3.41)
	access_panel.rotation.x = -0.33
	access_lamp = F.finish("94f7de",0,0.85)
	F.box(access_panel,Vector3.ZERO,Vector3(0.57,0.23,0.022),F.finish("132328"))
	F.box(access_panel,Vector3(0,-0.075,0.017),Vector3(0.43,0.012,0.008),access_lamp)
	access_text = Label3D.new()
	access_text.font_size = 40
	access_text.pixel_size = 0.0017
	access_text.position = Vector3(0,0.02,0.02)
	access_text.text = "VENN   /   LIVE"
	access_panel.add_child(access_text)
	var metal := F.finish("34434b",0.54)
	beacon = F.finish("ffbc6c",0,2.4)
	F.box(platform,Vector3(0,-0.1,0),Vector3(3.8,0.2,2.6),metal)
	for side in [-1,1]:
		F.box(platform,Vector3(side*1.8,0.55,0),Vector3(0.1,1.1,2.5),metal)
		F.box(platform,Vector3(side*1.8,1.1,0),Vector3(0.15,0.1,2.5),beacon)
		F.pillar(platform,Vector3(side*1.72,3.8,0),0.025,0.025,7.6,metal)
	if s.route=="lift":
		F.box(platform,Vector3(0,1.4,1.18),Vector3(3.7,2.8,0.13),metal)
		F.box(platform,Vector3(0,2.84,0),Vector3(3.8,0.12,2.6),metal)
	F.box(platform,Vector3(0,0.1,-1.15),Vector3(3.72,0.18,0.08),beacon)
	var lamp := OmniLight3D.new()
	platform.add_child(lamp)
	lamp.position = Vector3(-1,1.8,-0.9)
	lamp.light_color = Color("ffd59c")
	lamp.light_energy = 2.2
	lamp.omni_range = 4.6
	_person(preload("res://assets/characters/mara.glb"),Vector3(-1.65,0,-3.9),1.73)
	_person(preload("res://assets/characters/nia.glb"),Vector3(-0.28,0,-3.15),1.67)
	_person(preload("res://assets/characters/adrian.glb"),Vector3(1.85,0,-4.7),1.81)
	lines = Story.confrontation(s)
	player.position = Vector3(0,0,-5.9)
	figure.rotation.y = PI
	figure.show()
	camera.make_current()


func _person(asset: PackedScene, pos: Vector3, height: float) -> void:
	var person := Staff.new()
	actors.add_child(person)
	person.position = pos
	person.setup(asset,height)
	person.attentive = true
	person.aim = Vector3(0,1.65,-5.9)
	person.rotation.y = PI + pos.x*0.24


func next_scene() -> bool:
	if reveal:
		return false
	if not credits:
		credits = true
		lines = ["THE HUMAN VARIABLE\nThe Last Transfer",
			"Original story and game design   /   Siddhant Sarthak\nBuilt with Godot",
			"Figures   /   Mint     •     Materials and sky   /   Poly Haven\nMetal   /   ambientCG     •     Original score and effects   /   Sound"]
	else:
		reveal = true
		session.reveal()
		lines = Story.after_credits(session)
	return true


func frame(index: int, progress: float) -> void:
	var t := smoothstep(0,1,progress)
	var from := Vector3(3.4,2.25,-1.45)
	var to := Vector3(2.3,1.7,-2.1)
	var focus := Vector3(0,1.5,-5.75)
	var fov := 46.0
	sky.tonemap_exposure = 0.75
	sun.light_energy = 0.52
	key.visible = not credits
	if not credits and index < 14:
		for person: Staff in actors.get_children():
			person.aim = figure.get_parent().position+Vector3.UP*1.65
		if index!=13:
			figure.animate(0,get_process_delta_time())
	if reveal:
		access_panel.hide()
		actors.hide()
		figure.show()
		figure.get_parent().position = platform.position + Vector3(0,0,-0.12)
		figure.rotation.y = 0.0
		figure.animate(0,get_process_delta_time())
		from = Vector3(1.4,-1.5,-11.8)
		to = Vector3(0.6,-1.82,-10.85)
		if index==0:
			from = Vector3(2.1,-1.86,-11.5)
			to = Vector3(1.5,-1.7,-11.1)
		focus = platform.position+Vector3.UP*1.6
		fov = 39
	elif credits:
		figure.hide()
		actors.hide()
		from = Vector3(0,3.6,-6.9)
		to = Vector3(0,4.1,-7.2)
		focus = Vector3(47,3,-191)
	elif index==0:
		from = Vector3(2.7,2.8,-6.65)
		to = Vector3(1.2,2.5,-6.8)
		focus = platform.position+Vector3.UP
	elif index==9:
		access_text.text = "ACCESS REVOKED"
		access_lamp.albedo_color = Color("ff855a")
		access_lamp.emission = access_lamp.albedo_color
		from = Vector3(1.94,1.58,-2.22)
		to = Vector3(1.6,1.5,-2.52)
		focus = access_panel.position
		fov = 37
	elif index in [1,4,5,10,18] and speaker != "Nia":
		from = Vector3(0.6,1.72,-6.3)
		to = Vector3(1.12,1.63,-6.35)
		focus = Vector3(1.85,1.58,-4.7)
	elif index in [2,7,12]:
		from = Vector3(-0.38,1.6,-6.42)
		to = Vector3(-0.86,1.65,-6.34)
		focus = Vector3(-1.65,1.55,-3.9)
	elif index in [3,6,13,17,18,10]:
		from = Vector3(0.7,1.52,-5.45)
		to = Vector3(0.3,1.57,-5.14)
		focus = Vector3(-0.28,1.52,-3.15)
	elif index==14:
		figure.hide()
		beacon.emission_energy_multiplier = 0.0
		from = Vector3(0.7,1.54,-4.9)
		to = Vector3(0.4,1.8,-6.4)
		focus = edge+Vector3.UP*0.98
	elif index in [15,16]:
		figure.hide()
		from = Vector3(-0.6,2.1,-5.7)
		to = Vector3(0,2.1,-6.5)
		focus = Vector3(47,2,-191)
	elif index==11:
		from = Vector3(-0.7,1.64,-3.8)
		to = Vector3(-0.41,1.63,-4.18)
	if not credits and index==12:
		figure.rotation.y = lerp_angle(PI,0.0,t)
	if not credits and index==13:
		figure.rotation.y = 0.0
		var stride := smoothstep(0.12,0.92,progress)
		var next_z := -5.9-1.05*stride
		var speed := absf(figure.get_parent().position.z-next_z)/maxf(get_process_delta_time(),0.001)
		figure.get_parent().position.z = next_z
		figure.animate(speed,get_process_delta_time())
		from = Vector3(1.45,1.65,-5.3)
		to = Vector3(1.75,1.65,-5.8)
		focus = figure.get_parent().position+Vector3.UP*1.55
	camera.position = from.lerp(to,t)
	camera.look_at(focus)
	camera.fov = fov


func restore() -> void:
	sky.tonemap_exposure = exposure
	sky.ambient_light_energy = original_ambient
	sky_material.set_shader_parameter("night",0.0)
	sun.light_color = original_color
	figure.rotation.y = original_yaw
	sun.light_energy = sunlight
	figure.show()
