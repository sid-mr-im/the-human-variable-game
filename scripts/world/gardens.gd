extends RefCounted

const F := preload("res://scripts/world/forms.gd")
const DIR := "res://assets/environments/meridian/"
const LEAVES := preload("res://assets/shaders/leaves.gdshader")


static func _leaf(id: String, atlas: String) -> Material:
	var mat := F.shaded(LEAVES)
	mat.set_shader_parameter("base_map",load(DIR+atlas+"_diff_1k.jpg"))
	mat.set_shader_parameter("bump",load(DIR+atlas+"_nor_gl_1k.jpg"))
	mat.set_shader_parameter("packed_map",load(DIR+atlas+"_arm_1k.jpg"))
	mat.set_shader_parameter("cutout",load(DIR+id+"_alpha.png"))
	return mat


static func _bark(id: String) -> StandardMaterial3D:
	var mat := F.finish("d7cabe")
	mat.albedo_texture = load(DIR+id+"_diff_1k.jpg")
	mat.normal_enabled = true
	mat.normal_texture = load(DIR+id+"_nor_gl_1k.jpg")
	mat.roughness_texture = load(DIR+id+"_arm_1k.jpg")
	mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	mat.roughness = 1.0
	mat.ao_enabled = true
	mat.ao_texture = mat.roughness_texture
	return mat


static func _instances(parent: Node3D, mesh: Mesh, transforms: Array[Transform3D], mat: Material) -> void:
	var obj := F.batch(parent,transforms,mat)
	obj.multimesh.mesh = mesh
	obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	obj.visibility_range_end = 33.0


static func plant(parent: Node3D, locations: Array[Vector3], rng: RandomNumberGenerator) -> void:
	if not ResourceLoader.exists(DIR+"tree.glb") or not ResourceLoader.exists(DIR+"shrub.glb"):
		return
	var tree: Node3D = load(DIR+"tree.glb").instantiate()
	var shrub: Node3D = load(DIR+"shrub.glb").instantiate()
	var canopies: Array[Transform3D] = []
	var border: Array[Transform3D] = []
	for p in locations:
		var size := rng.randf_range(0.95,1.09)
		var axes := Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled_local(Vector3(size,0.96,size))
		canopies.append(Transform3D(axes,p+Vector3.UP*0.56))
		for j in 15:
			var pos := p+Vector3((j%3-1)*0.81,0.565,(int(j/3)-2)*0.65)
			var scale := Vector3(1.12,rng.randf_range(0.37,0.54),1.12)
			border.append(Transform3D(Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled_local(scale),pos))
	var mats := {"Leaves":_leaf("island_tree_01","island_tree_01_leaves"),
		"Twigs":_bark("island_tree_01_branches"), "Trunk":_bark("island_tree_01")}
	for part: MeshInstance3D in tree.find_children("*","MeshInstance3D",true,false):
		_instances(parent,part.mesh,canopies,mats[part.name])
	var ground := shrub.find_child("Shrub",true,false) as MeshInstance3D
	_instances(parent,ground.mesh,border,_leaf("shrub_02","shrub_02"))
	tree.free()
	shrub.free()
