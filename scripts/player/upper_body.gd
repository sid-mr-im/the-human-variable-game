extends AnimationTree
## One second per stride. Keys describe shoulder pitch and elbow flexion in degrees.
## Right arm trails half a cycle. The chest and feet remain independently controlled.
const IDLE := [[3,-6],[3,-6]]
const WALK := [[20,-9],[16,-7],[3,-8],[-11,-14],[-16,-19],[-10,-20],[2,-16],[14,-12]]
const RUN := [[45,-52],[24,-57],[-7,-74],[-19,-86],[-14,-91],[17,-82],[47,-68],[56,-55]]


func setup() -> void:
	var player := AnimationPlayer.new()
	add_child(player)
	var library := AnimationLibrary.new()
	player.add_animation_library("",library)
	var blend := AnimationNodeBlendSpace1D.new()
	blend.min_space = 0
	blend.max_space = 2
	blend.sync = true
	for i in 3:
		var clip := AnimationNodeAnimation.new()
		clip.animation = [&"idle",&"walk",&"run"][i]
		library.add_animation(clip.animation,_cycle([IDLE,WALK,RUN][i],i))
		blend.add_blend_point(clip,i,-1,clip.animation)
	player.root_node = "../.."
	anim_player = get_path_to(player)
	root_node = ".."
	tree_root = blend
	callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	active = true


func _cycle(keys: Array, intensity: int) -> Animation:
	var clip := Animation.new()
	clip.loop_mode = Animation.LOOP_LINEAR
	for side in ["L","R"]:
		var left: bool = side=="L"
		for joint in ["Arm","Forearm","Hand"]:
			var track := clip.add_track(Animation.TYPE_ROTATION_3D)
			clip.track_set_path(track,NodePath("Model/Venn/Skeleton3D:"+joint+side))
			clip.track_set_interpolation_type(track,Animation.INTERPOLATION_CUBIC)
			for i in keys.size():
				var j := i if left else (i+(keys.size()>>1))%keys.size()
				var key: Array = keys[j]
				var angle := Vector3(deg_to_rad(key[0]),0,(1 if left else -1)*(0.022+0.015*intensity*intensity))
				if joint=="Forearm":
					angle = Vector3(deg_to_rad(key[1]),0,0)
				elif joint=="Hand":
					angle = Vector3(deg_to_rad(-3-key[0]*0.13),0,0)
				clip.rotation_track_insert_key(track,float(i)/keys.size(),Quaternion.from_euler(angle))
	return clip
