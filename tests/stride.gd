extends SceneTree
## Sample the imported skin in engine space without translating the physics body.
const Elias := preload("res://scenes/characters/elias.tscn")
var failure := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var actor := Elias.instantiate()
	root.add_child(actor)
	var figure = actor.figure
	var skin: MeshInstance3D = figure.skeleton.get_node("EliasTailoring")
	print("Skin height ",skin.get_aabb().size.y," bones ",figure.skeleton.get_bone_count())
	if figure.skeleton.get_bone_count()!=17 or not is_equal_approx(skin.get_aabb().end.y,1.82):
		failure = true
	for speed: float in [0.0,actor.WALK,actor.RUN]:
		for n in 50:
			figure.animate(speed,1.0/60)
		var run: bool = speed>actor.WALK
		var stride := 3.07 if run else 1.60
		var t_end := 0.278 if run else 0.51
		var contact := PackedFloat32Array()
		var sliding := PackedFloat32Array()
		var clearance := 0.0
		for i in 41:
			figure.phase = i/40.0
			figure.animate(speed,0.0)
			figure.skeleton.force_update_all_bone_transforms()
			await RenderingServer.frame_post_draw
			var bone: Transform3D = figure.skeleton.get_bone_global_pose(figure.joints.FootL)
			var mesh := skin.bake_mesh_from_current_skeleton_pose()
			if mesh == null:
				quit(2)
				return
			var pos: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var sole := 2.0
			for v in pos:
				if v.x>0: sole = minf(sole,v.y)
			clearance = maxf(clearance,sole)
			if figure.phase <= t_end:
				contact.append(sole)
				sliding.append(bone.origin.z+figure.phase*stride*signf(speed))
		contact.sort()
		print("Peak shoe lift ",clearance)
		if speed>0 and clearance<0.10: failure = true
		sliding.sort()
		print("At ",speed," m/s   support sole mm [%.2f, %.2f], ankle drift %.2f mm" % [
			contact[0]*1000,contact[-1]*1000,(sliding[-1]-sliding[0])*1000])
		if maxf(absf(contact[0]),absf(contact[-1]))>0.015 or sliding[-1]-sliding[0]>0.024:
			failure = true
	if not actor.position.is_zero_approx(): failure = true
	actor.queue_free()
	quit(1 if failure else 0)
