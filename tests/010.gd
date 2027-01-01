extends SceneTree
## Validate skin coverage and pose blending independently of the web film.
const Staff := preload("res://scripts/player/staff.gd")
var errors := 0

class Stage extends Control:
	var run := preload("res://scripts/architect/bell.gd").new()
	var walking := false

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for id in ["adrian","inez","leon","mara","nia"]:
		var actor := Staff.new()
		root.add_child(actor)
		actor.setup(load("res://assets/characters/"+id+".glb"),1.74)
		var rig := actor.skeleton
		var part := actor.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
		var mesh := part.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = mesh[Mesh.ARRAY_VERTEX]
		var w: PackedFloat32Array = mesh[Mesh.ARRAY_WEIGHTS]
		var b: PackedInt32Array = mesh[Mesh.ARRAY_BONES]
		var used := {}
		for i in vertices.size():
			var total := 0.0
			for j in 4:
				var k := 4*i+j
				total += w[k]
				if w[k]>0.001: used[b[k]] = true
				if w[k]<0 or (vertices[i].y < -0.5 and j>0 and w[k]>0): errors+=1
			if absf(total-1.0)>0.001: errors+=1
		if rig.get_bone_count()!=7 or used.size()!=7: errors+=1
		actor.aim = Vector3(1.3,1.6,1.2)
		for frame in 240:
			actor.attentive = frame>=60 and frame<180
			var old := rig.get_bone_pose_rotation(2)
			actor._process(1.0/60)
			if old.angle_to(rig.get_bone_pose_rotation(2))>0.08: errors+=1
			for index in 7:
				if not rig.get_bone_pose(index).is_finite(): errors+=1
		print(id," vertices ",vertices.size()," driven joints ",used.size()," cumulative errors ",errors)
		actor.free()
	await _rooms()
	quit(1 if errors else 0)

func _rooms() -> void:
	var game = load("res://scenes/world/main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.bell = Stage.new()
	for id in ["mara","press","adrian","walk"]:
		game._bell_view(id,true)
		if not game.opening.position.is_equal_approx(Vector3(0,game.eye_level+0.02,3.8)): errors+=1
		game._bell_view("",true)
	game._bell_view("mara",false)
	for i in 12: await process_frame
	# Interrupt a live approach, then restore an instant view and check fresh state.
	game._bell_view("press",true)
	game._bell_view("mara",true)
	var room = game.room
	if room.slip.rotation.z!=0: errors+=1
	room.reveal_spool(true,true)
	if room.slip.rotation.z<2.9: errors+=1
	game._bell_view("adrian",true)
	game._bell_view("walk",true)
	if room.slip.rotation.z!=0: errors+=1
	print("Instant cameras, interrupted approach, shared trolley reset. Cumulative errors ",errors)
	game.bell.free()
	game.free()
