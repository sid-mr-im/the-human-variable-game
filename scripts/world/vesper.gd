extends Node3D
## The terrace floor is y=0. The waterfront below it is scenery only.

const Forms := preload("res://scripts/world/forms.gd")
const Terrace := preload("res://scripts/world/terrace.gd")
const RELAY := Terrace.RELAY
const SUN := Vector3(-0.484,0.19,-1.0)
const TOWER := Vector3(47, 0, -191)
const SKY := preload("res://assets/shaders/vesper_sky.gdshader")
const WATER := preload("res://assets/shaders/harbour.gdshader")
const Skyline := preload("res://scripts/world/skyline.gd")

var graphite := Forms.finish("283337", 0.42)
var brass := Forms.finish("b98957", 0.58)
var pale := Forms.finish("d2c8b5")
var light := Forms.finish("ffce82", 0.1, 2.2)
var body := Terrace.new()
var train := Node3D.new()
var environment: Environment
var sunlight: DirectionalLight3D



func _ready() -> void:
	_atmosphere()
	add_child(Skyline.new())
	Forms.box(self,Vector3(0,-48,0),Vector3(1500,1,1500),Forms.shaded(WATER))
	_broadcast_tower()
	_viaduct()
	body.name = "Terrace"
	add_child(body)



func _atmosphere() -> void:
	var sky := Sky.new()
	var material := Forms.shaded(SKY)
	material.set_shader_parameter("panorama",preload("res://assets/environments/meridian/kloppenheim_06_puresky_2k.hdr"))
	material.set_shader_parameter("light_dir",SUN.normalized())
	sky.sky_material = material
	var env := Environment.new()
	environment = env
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_color = Color("c5d7ec")
	env.ambient_light_energy = 0.68
	env.ambient_light_sky_contribution = 0.37
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.81
	env.tonemap_white = 4.3
	env.fog_enabled = true
	env.fog_light_color = Color("c8b7b1")
	env.fog_density = 0.00082
	env.fog_sky_affect = 0.03
	env.fog_sun_scatter = 0.024
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sunlight = sun
	sun.light_color = Color("ffd09e")
	sun.light_energy = 2.3
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 27.0
	sun.shadow_blur = 1.5
	add_child(sun)
	sun.look_at(-SUN)


func _broadcast_tower() -> void:
	var tower := Node3D.new()
	tower.name = "VesperBroadcast"
	add_child(tower)
	tower.position = TOWER
	var nickel := Forms.finish("838887",0.6)
	var red := Forms.finish("a23d2b")
	var glazing := Forms.finish("263844",0.46)
	glazing.roughness = 0.18
	var lit := Forms.finish("ffc679",0.05,0.9)
	var structure: Array[Transform3D] = []
	var panes: Array[Transform3D] = []
	Forms.pillar(tower,Vector3(0,-8,0),6.1,2.19,82,graphite,40)
	for i in 6:
		var angle := TAU*i/6
		var fin := Forms.pillar(tower,Vector3(sin(angle)*4.96,-7,cos(angle)*4.96),2.18,0.91,84,body.finish.concrete,10)
		fin.rotation = Vector3(-0.068,angle,0)
	# Structural skirt, broadcast gallery, louvred service floor, observation roof.
	for spec in [
		[31.5,3.4,8.7,4.1,graphite], [33.6,8.9,9.3,0.57,nickel],
		[34.6,9.3,10.4,1.48,glazing], [35.59,10.9,11.21,0.56,graphite],
		[37.23,10.56,11.3,2.86,glazing], [38.68,11.72,11.72,0.37,nickel],
		[39.9,11.7,10.22,2.13,graphite], [41.02,10.52,10.52,0.35,nickel],
		[42.28,8.85,8.85,2.22,glazing], [43.52,9.1,8.75,0.31,nickel],
		[45.0,5.01,4.53,3.12,body.finish.concrete], [46.84,5.21,5.21,0.44,nickel],
		[49.14,3.41,3.41,4.37,graphite], [51.5,3.9,3.9,0.6,pale]]:
		Forms.pillar(tower,Vector3.UP*spec[0],spec[1],spec[2],spec[3],spec[4],64)
	for i in 80:
		var basis := Basis(Vector3.UP,TAU*i/80)
		for spec in [[10.98,37.24,2.73],[8.86,42.3,2.21],[10.36,41.58,1.08]]:
			var p := basis*Vector3(0,spec[1],spec[0])
			structure.append(Transform3D(basis.scaled_local(Vector3(0.112,spec[2],0.42)),p))
		if (i/5)%3 != 0:
			panes.append(Transform3D(basis.scaled_local(Vector3(0.673,0.72,0.18)),basis*Vector3(0,36.73,10.89)))
		if i%5==0:
			structure.append(Transform3D(basis.scaled_local(Vector3(0.58,3.34,0.67)),basis*Vector3(0,49.28,3.49)))
			structure.append(Transform3D(basis.scaled_local(Vector3(0.13,2.93,0.13)),basis*Vector3(0,47.18,5.02)))
	for h in [39.41,40.13,42.14,42.96]:
		var r: float = 11.49-(h-39.41)*0.71 if h<41 else 8.97
		Forms.pillar(tower,Vector3.UP*h,r,r,0.158,nickel,64)
	for i in 8:
		var start := 1.07-i*0.115
		var y := 53.0+i*2.42
		Forms.pillar(tower,Vector3.UP*y,start,start-0.105,2.45,red if i%2 else pale)
		if i<4:
			Forms.pillar(tower,Vector3.UP*(y+1.12),start+0.62,start+0.62,0.23,nickel)
			for dir in [-1,1]:
				structure.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.19,2.74,0.28)),Vector3((start+0.44)*dir,y,0)))
	Forms.pillar(tower,Vector3.UP*71,0.38,0.38,0.93,Forms.finish("ff4632",0,3))
	Forms.batch(tower,structure,nickel)
	Forms.batch(tower,panes,lit)


func _viaduct() -> void:
	var deck := Vector3(0,-18,-86)
	Forms.box(self,deck,Vector3(320,2.1,6),graphite)
	Forms.box(self,deck+Vector3(0,0.5,3),Vector3(320,0.19,0.1),brass)
	for i in range(-7,8):
		Forms.box(self,Vector3(i*20,-33,-86),Vector3(1.6,30,3.8),graphite)
	add_child(train)
	train.position = Vector3(-51,-15.5,-86)
	for i in 5:
		var pos := Vector3(i*8.3,0,0)
		Forms.box(train,pos,Vector3(8,2.4,2.8),pale)
		Forms.box(train,pos+Vector3(0,0.25,1.42),Vector3(7.5,0.86,0.08),graphite)
		for j in 5:
			Forms.box(train,pos+Vector3(j*1.4-2.8,0.25,1.48),Vector3(1,0.62,0.05),light)


func _process(delta: float) -> void:
	train.position.x = wrapf(train.position.x+delta*7.5, -182, 144)

# Terrace only. Keep the separate finale's sky and light cues independent.
func evening(t: float) -> void:
	var dusk := smoothstep(0.0,1.0,t)
	sunlight.light_energy = lerpf(2.05,0.64,dusk)
	sunlight.light_color = Color("ffbe89").lerp(Color("fb875d"),dusk)
	environment.fog_density = lerpf(0.00112,0.0021,dusk)
	environment.fog_light_color = Color("cdafa2").lerp(Color("766678"),dusk)
	environment.ambient_light_energy = lerpf(0.61,0.4,dusk)
	var sky := environment.sky.sky_material as ShaderMaterial
	var blend := snappedf(0.63*dusk,0.025)
	if sky.get_shader_parameter("night")!=blend:
		sky.set_shader_parameter("night",blend)
