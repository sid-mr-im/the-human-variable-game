extends RefCounted
## Small construction helpers. Measurements are metres, local to the supplied node.

static func finish(color: String, metal := 0.0, glow := 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.metallic = metal
	mat.roughness = 0.56
	if glow > 0.0:
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		mat.emission_energy_multiplier = glow
	return mat


static func shaded(shader: Shader) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	return mat


static func place(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	obj.mesh = mesh
	obj.material_override = mat
	parent.add_child(obj)
	obj.position = pos
	return obj


static func box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return place(parent, mesh, pos, mat)


static func pillar(parent: Node3D, pos: Vector3, bottom: float, top: float,
		height: float, mat: Material, sides := 24) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = sides
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = height
	return place(parent, mesh, pos, mat)


static func oval(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 16
	mesh.rings = 9
	var obj := place(parent, mesh, pos, mat)
	obj.scale = size
	return obj


static func solid(body: StaticBody3D, pos: Vector3, size: Vector3) -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	collision.position = pos


## Batch repeated distant architecture into one draw per material.
static func batch(parent: Node3D, blocks: Array[Transform3D], mat: Material) -> MultiMeshInstance3D:
	var node := MultiMeshInstance3D.new()
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = BoxMesh.new()
	multi.instance_count = blocks.size()
	for i in blocks.size():
		multi.set_instance_transform(i, blocks[i])
	node.multimesh = multi
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node


## Small bevels catch the low sun on joinery and castings. Projected finishes need no UV seams.
static func bevel(parent: Node3D, pos: Vector3, size: Vector3, mat: Material, radius := 0.009) -> MeshInstance3D:
	var half := size*0.5
	var r := minf(radius,half[half.min_axis_index()]*0.78)
	var core := half-Vector3.ONE*r
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for axis in 3:
		for sign_x in [-1.0,1.0]:
			var face: Array[Vector3] = []
			for i in 16:
				var point := Vector3.ZERO
				point[axis] = half[axis]*sign_x
				for j in 2:
					var d := (axis+j+1)%3
					var idx := i%4 if j==0 else int(i/4)
					point[d] = [-half[d],-core[d],core[d],half[d]][idx]
				face.append(point)
			for row in 3:
				for col in 3:
					var order := [0,4,1,1,4,5] if sign_x>0 else [0,1,4,1,5,4]
					for idx: int in order:
						var p := face[row*4+col+idx]
						var inner := p.clamp(-core,core)
						var n := (p-inner).normalized()
						st.set_normal(n)
						st.add_vertex(inner+r*n)
	st.index()
	return place(parent,st.commit(),pos,mat)
