extends Node3D
## Relative performance layered over the distinct scanned rest poses.
const Talk := preload("res://scripts/player/conversation.gd")
const F := preload("res://scripts/world/forms.gd")
var role := ""
var focus := 0.0
var speaking := 0.0
var rate := 1.0
static var meshes := {}
static var mobile_meshes := {}
var mobile := false
var foot_phase := 0.0
var stride := 0.0
const NECK := Vector3(0,0.615,0.015)
const SPINE := Vector3(0,0.03,0)
var skeleton := Skeleton3D.new()
var aim := Vector3.ZERO
var attentive := false
var elapsed := 0.0
var gaze := Vector2.ZERO


func setup(asset: PackedScene, height: float, patrol := false) -> void:
	mobile = patrol
	role = asset.resource_path.get_file().get_basename()
	elapsed = float(role.hash()%101)*0.18
	rate = 0.89+float(role.hash()%23)*0.01
	var model := asset.instantiate() as Node3D
	add_child(model)
	model.scale = Vector3.ONE * (height/1.907)
	model.position = Vector3.UP*height*0.5
	var parts := model.find_children("*","MeshInstance3D",true,false)
	if parts.size()!=1:
		return
	var part := parts[0] as MeshInstance3D
	var source := part.mesh as ArrayMesh
	if not source or source.get_surface_count()!=1:
		return
	model.add_child(skeleton)
	skeleton.add_bone("Base")
	skeleton.add_bone("Chest")
	skeleton.add_bone("Head")
	skeleton.set_bone_parent(1,0)
	skeleton.set_bone_parent(2,1)
	skeleton.set_bone_rest(1,Transform3D(Basis.IDENTITY,SPINE))
	skeleton.set_bone_rest(2,Transform3D(Basis.IDENTITY,NECK-SPINE))
	skeleton.reset_bone_poses()
	var skin := Skin.new()
	skin.add_bind(0,Transform3D.IDENTITY)
	skin.add_bind(1,Transform3D(Basis.IDENTITY,-SPINE))
	skin.add_bind(2,Transform3D(Basis.IDENTITY,-NECK))
	for side: int in [-1,1]:
		var parent := 1
		var previous := SPINE
		for pivot: Vector3 in [Vector3(side*0.19,0.49,-0.03),Vector3(side*0.249,0.165,0.0)]:
			var index := skeleton.get_bone_count()
			skeleton.add_bone("Arm%d"%index)
			skeleton.set_bone_parent(index,parent)
			skeleton.set_bone_rest(index,Transform3D(Basis.IDENTITY,pivot-previous))
			skin.add_bind(index,Transform3D(Basis.IDENTITY,-pivot))
			parent = index
			previous = pivot
	if mobile:
		for side: int in [-1,1]:
			var parent := 0
			var previous := Vector3.ZERO
			for joint: Vector3 in [Vector3(side*0.1,-0.04,0),Vector3(side*0.1,-0.46,0)]:
				var bone := skeleton.get_bone_count()
				skeleton.add_bone("Leg%d"%bone)
				skeleton.set_bone_parent(bone,parent)
				skeleton.set_bone_rest(bone,Transform3D(Basis.IDENTITY,joint-previous))
				skin.add_bind(bone,Transform3D(Basis.IDENTITY,-joint))
				parent = bone
				previous = joint
	skeleton.reset_bone_poses()
	var cache := mobile_meshes if mobile else meshes
	if not cache.has(source):
		cache[source] = _skin(source,role,mobile)
	part.mesh = cache[source]
	var cloth := source.surface_get_material(0).duplicate() as StandardMaterial3D
	cloth.vertex_color_use_as_albedo = true
	cloth.vertex_color_is_srgb = true
	part.material_override = cloth
	part.skin = skin
	part.skeleton = part.get_path_to(skeleton)
	# The other scans already carry a folder, a register or a microphone.
	if role not in ["leon","adrian"]: return
	# Anchor work to the moving forearm, in the source's centred coordinates.
	var grip := BoneAttachment3D.new()
	skeleton.add_child(grip)
	grip.bone_idx = 6
	var anchor := Vector3(-0.033,0.092,0.205) if role=="leon" else Vector3(0,-0.294,0.096)
	var file := F.bevel(grip,anchor,Vector3(0.18,0.012,0.24),F.finish("73412a" if role=="adrian" else "243030"))
	file.rotation.x = 0.28 if role=="leon" else 1.07
	F.box(file,Vector3.UP*0.009,Vector3(0.165,0.005,0.222),F.finish("d7c9ae"))
	for line in 5:
		F.box(file,Vector3(-0.01,0.012,0.07-line*0.024),Vector3(0.107,0.001,0.005),F.finish("564841"))


static func _skin(source: ArrayMesh, id: String, legs: bool) -> ArrayMesh:
	var arrays := source.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	bones.resize(vertices.size()*4)
	weights.resize(vertices.size()*4)
	var colors := PackedColorArray()
	colors.resize(vertices.size())
	var fabric := Color({"inez":"73906c","leon":"dad1bc","mara":"94a2bd","nia":"ee925d","adrian":"aba6a0"}.get(id,"ffffff"))
	var face := Color({"nia":"ae7256","adrian":"ac8068","mara":"d3a488","inez":"ecc6ac"}.get(id,"fff4e9"))
	for i in vertices.size():
		var pos := vertices[i]
		var bare := maxf(smoothstep(0.5,0.62,pos.y),smoothstep(0.145,0.212,absf(pos.x))*(1.0-smoothstep(0.17,0.3,pos.y)))
		colors[i] = fabric.lerp(face,bare)
		if id=="adrian": colors[i] = colors[i].lerp(Color("655d5a"),smoothstep(0.813,0.863,pos.y))
		if legs and pos.y < -0.13 and (absf(pos.x)<0.188 or pos.y < -0.41):
			var thigh := 7 if pos.x<0 else 9
			var blend := 1.0-smoothstep(-0.25,-0.13,pos.y)
			var knee := 1.0-smoothstep(-0.54,-0.38,pos.y)
			bones[4*i+1] = thigh
			bones[4*i+2] = thigh+1
			weights[4*i] = 1.0-blend
			weights[4*i+1] = blend*(1.0-knee)
			weights[4*i+2] = blend*knee
			continue
		var upper := smoothstep(-0.12,0.38,pos.y)
		var head := smoothstep(0.58,0.73,pos.y)*(1.0-smoothstep(0.125,0.205,absf(pos.x)))
		bones[4*i+1] = 1
		bones[4*i+2] = 2
		weights[4*i] = 1.0-upper
		weights[4*i+1] = upper-head
		weights[4*i+2] = head
		var arm := smoothstep(0.176,0.23,absf(pos.x))*smoothstep(-0.41,-0.22,pos.y)*(1.0-smoothstep(0.44,0.58,pos.y))
		if arm>0.0:
			var first := 3 if pos.x<0 else 5
			var elbow := 1.0-smoothstep(0.09,0.24,pos.y)
			bones[4*i+2] = first
			bones[4*i+3] = first+1
			weights[4*i] *= 1.0-arm
			weights[4*i+1] *= 1.0-arm
			weights[4*i+2] = arm*(1.0-elbow)
			weights[4*i+3] = arm*elbow
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	var posed := ArrayMesh.new()
	posed.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	posed.surface_set_material(0,source.surface_get_material(0))
	return posed


func _process(delta: float) -> void:
	if not is_visible_in_tree() or skeleton.get_bone_count()<7:
		return
	elapsed += delta*rate
	if mobile:
		for leg in 2:
			var phase := foot_phase+PI*leg
			var knee := 0.39*maxf(0,sin(phase))*stride
			var angle := -0.29*cos(phase)*stride-knee*0.5
			skeleton.set_bone_pose_rotation(7+leg*2,Quaternion(Vector3.RIGHT,angle))
			skeleton.set_bone_pose_rotation(8+leg*2,Quaternion(Vector3.RIGHT,knee))
	speaking = lerpf(speaking,float(attentive),1.0-exp(-delta*4))
	focus = lerpf(focus,1.0-speaking,1.0-exp(-delta*2.2))
	var f := fposmod(elapsed*40.0/2.933,40.0)
	var tracks := [Talk.UPPERARM_R,Talk.LOWERARM_R,Talk.UPPERARM_L,Talk.LOWERARM_L]
	for i in 4:
		var pose: Vector3 = tracks[i][int(f)].lerp(tracks[i][int(f)+1],f-floorf(f))
		pose *= speaking*0.55
		if (i>=2)==(role in ["leon","adrian"]):
			var bend := float({"mara":0.32,"leon":0.14,"inez":0.25,"nia":0.04}.get(role,0.42))
			pose.x -= bend*(0.56+0.44*focus)+0.042*sin(elapsed*2.4+i)
		skeleton.set_bone_pose_rotation(i+3,Quaternion.from_euler(pose))
	var wanted := Vector2(0.31*focus+0.018*sin(elapsed*0.6),0.047*sin(elapsed*0.79))
	if attentive:
		var direction := to_local(aim)-Vector3.UP*1.56
		wanted.y = clampf(atan2(direction.x,direction.z),-0.28,0.28)
		wanted.x = clampf(-atan2(direction.y,Vector2(direction.x,direction.z).length()),-0.12,0.14)
	gaze = gaze.lerp(wanted,1.0-exp(-delta*5))
	var breath := 0.007*sin(elapsed*1.83)
	skeleton.set_bone_pose_rotation(1,Quaternion.from_euler(Vector3(breath,gaze.y*0.16,0.021*sin(elapsed*0.81))))
	skeleton.set_bone_pose_rotation(2,Quaternion.from_euler(Vector3(gaze.x-breath,gaze.y*0.84,0.012*sin(elapsed*0.49))))
