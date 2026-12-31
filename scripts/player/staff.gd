extends Node3D
## Retain the source poses and materials. Skin the upper body once per model,
## keeping the feet planted for dialogue. The two pivots are in model space.
static var meshes := {}
const NECK := Vector3(0,0.615,0.015)
const SPINE := Vector3(0,0.03,0)
var skeleton := Skeleton3D.new()
var aim := Vector3.ZERO
var attentive := false
var elapsed := 0.0
var gaze := Vector2.ZERO


func setup(asset: PackedScene, height: float) -> void:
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
	if not meshes.has(source):
		meshes[source] = _skin(source)
	part.mesh = meshes[source]
	part.skin = skin
	part.skeleton = part.get_path_to(skeleton)


static func _skin(source: ArrayMesh) -> ArrayMesh:
	var arrays := source.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	bones.resize(vertices.size()*4)
	weights.resize(vertices.size()*4)
	for i in vertices.size():
		var pos := vertices[i]
		var upper := smoothstep(-0.12,0.38,pos.y)
		var head := smoothstep(0.58,0.73,pos.y)*(1.0-smoothstep(0.125,0.205,absf(pos.x)))
		bones[4*i+1] = 1
		bones[4*i+2] = 2
		weights[4*i] = 1.0-upper
		weights[4*i+1] = upper-head
		weights[4*i+2] = head
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	var posed := ArrayMesh.new()
	posed.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	posed.surface_set_material(0,source.surface_get_material(0))
	return posed


func _process(delta: float) -> void:
	if not skeleton.is_inside_tree():
		return
	elapsed += delta
	var wanted := Vector2(0.018*sin(elapsed*0.6),0.047*sin(elapsed*0.79))
	if attentive:
		var direction := to_local(aim)-Vector3.UP*1.56
		wanted.y = clampf(atan2(direction.x,direction.z),-0.28,0.28)
		wanted.x = clampf(-atan2(direction.y,Vector2(direction.x,direction.z).length()),-0.12,0.14)
	gaze = gaze.lerp(wanted,1.0-exp(-delta*5))
	var breath := 0.007*sin(elapsed*1.83)
	skeleton.set_bone_pose_rotation(1,Quaternion.from_euler(Vector3(breath,gaze.y*0.16,0.009*sin(elapsed*0.81))))
	skeleton.set_bone_pose_rotation(2,Quaternion.from_euler(Vector3(gaze.x-breath,gaze.y*0.84,0.012*sin(elapsed*0.49))))
