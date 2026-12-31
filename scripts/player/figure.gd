extends Node3D
## In-place locomotion for the Venn rig. Only the body controller translates in world space.
## The character asset faces local +Z. The visual root turns it to the controller's -Z.

const SUIT := preload("res://assets/shaders/tailoring.gdshader")
const LEG := 0.828
@onready var skeleton: Skeleton3D = $Model/Venn/Skeleton3D
var arms := preload("res://scripts/player/upper_body.gd").new()
var joints := {}
var phase := 0.0
var breath := 0.0
var weight := 0.0
var sprint := 0.0


func _ready() -> void:
	for i in skeleton.get_bone_count():
		joints[skeleton.get_bone_name(i)] = i
	var mesh: MeshInstance3D = skeleton.get_node("EliasTailoring")
	var original := mesh.mesh.surface_get_material(0) as StandardMaterial3D
	var suit := ShaderMaterial.new()
	suit.shader = SUIT
	suit.set_shader_parameter("cloth",original.albedo_texture)
	suit.set_shader_parameter("detail",original.normal_texture)
	suit.set_shader_parameter("orm",original.roughness_texture)
	suit.set_shader_parameter("fabric",preload("res://assets/materials/terrace/poly_wool_herringbone_diff_1k.jpg"))
	suit.set_shader_parameter("weave",preload("res://assets/materials/terrace/poly_wool_herringbone_nor_gl_1k.jpg"))
	suit.set_shader_parameter("fabric_arm",preload("res://assets/materials/terrace/poly_wool_herringbone_arm_1k.jpg"))
	mesh.set_surface_override_material(0,suit)
	add_child(arms)
	arms.setup()
	animate(0,0)


func _rotate(id: String, angles: Vector3) -> void:
	skeleton.set_bone_pose_rotation(joints[id],Quaternion.from_euler(angles))


func animate(speed: float, delta: float) -> void:
	weight = move_toward(weight,smoothstep(0.0,1.9,speed),delta*8.0)
	sprint = move_toward(sprint,smoothstep(2.7,5.5,speed),delta*5.5)
	# Distance-driven phase. During support the ankle travels backwards at body speed.
	var stride := lerpf(1.60,3.07,sprint)
	var step := delta*speed/stride
	phase = fposmod(phase+step,1.0)
	arms.set("parameters/blend_position",weight+sprint)
	arms.advance(step)
	breath += delta*1.77
	var contact := lerpf(0.51,0.278,sprint)
	var reach := stride*contact*0.5
	var wave := cos(TAU*(phase-contact*0.5+0.25))
	var stance := minf(fposmod(phase,0.5),contact)
	var travel := absf(reach-stride*stance)
	var drop := LEG-sqrt(LEG*LEG-travel*travel)+0.011
	if sprint>0:
		drop += sprint*0.07*cos(2.0*TAU*(phase-contact*0.5))
	var pelvis := skeleton.get_bone_rest(joints.Hips).origin
	pelvis.y -= drop*weight
	var shift := sin(breath*0.43)*(1.0-weight)
	pelvis.x += sin(TAU*phase)*0.022*weight+shift*0.012
	skeleton.set_bone_pose_position(joints.Hips,pelvis)
	var turn := wave*weight
	_rotate("Spine",Vector3(0.035*weight+0.16*sprint,0.093*turn,0.028*turn+shift*0.013))
	_rotate("Chest",Vector3(0.012*sin(breath),0.08*turn,0))
	_rotate("Neck",Vector3(-0.09*sprint,-0.10*turn,0))
	_rotate("Head",Vector3(-0.025+0.014*cos(breath),-0.07*turn+0.029*sin(breath*0.4),0))
	for i in 2:
		var side := "L" if i==0 else "R"
		var t := fposmod(phase+i*0.5,1.0)
		var swing := clampf((t-contact)/(1.0-contact),0.0,1.0)
		var lift := sin(PI*swing)
		var z := reach-stride*t if t<contact else reach*(2*smoothstep(0,1,swing)-1)
		var ankle := lift*(0.17+sprint*0.212)*(1.0+0.32*cos(PI*swing))
		var height := LEG-drop-ankle
		var knee := 2.0*acos(clampf(Vector2(height,z).length()/LEG,0,1))
		var hip := -atan2(z,height)-knee*0.5
		_rotate("Thigh"+side,Vector3(hip*weight,0,-pelvis.x/LEG))
		_rotate("Shin"+side,Vector3(knee*weight,0,0))
		_rotate("Foot"+side,Vector3((lift*(0.328+sprint*0.562)-hip-knee)*weight,0,pelvis.x/LEG))
