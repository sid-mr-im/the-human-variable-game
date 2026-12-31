extends SceneTree
## Exercise the real controller and skinned rig at a caller-selected physics tick rate.
var game
var player
var rate := 60
var failures := 0

func _initialize() -> void:
	rate = int(OS.get_cmdline_user_args()[0])
	Engine.physics_ticks_per_second = rate
	_run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func travel(seconds: float, orbit := false) -> void:
	for i in roundi(seconds*rate):
		var angle: float = player.figure.rotation.y
		if orbit: player.look(Vector2(500.0/rate,0))
		await physics_frame
		check(absf(angle_difference(angle,player.figure.rotation.y)) <= 10.01/rate,"turn discontinuity")
		check(absf(player.position.y)<0.04 and player.position.is_finite(),"floor")
		check(player.velocity.length()<5.65,"speed bound")

func _run() -> void:
	game = load("res://scenes/world/main.tscn").instantiate()
	root.add_child(game)
	game.finish_opening()
	game._capture(true)
	player = game.player
	await travel(0.3)
	var figure = player.figure
	var index: int = figure.joints.ArmL
	var rest: Quaternion = figure.skeleton.get_bone_pose_rotation(index)
	for i in 4:
		Input.action_press("forward")
		await travel(0.27)
		check(rest.angle_to(figure.skeleton.get_bone_pose_rotation(index))>0.01,"arm animation")
		Input.action_release("forward")
		await travel(0.32)
		check(player.velocity.length()<0.01 and figure.weight<0.01,"settle")
	for i in 8:
		var key := "back" if i%2==0 else "forward"
		Input.action_press(key)
		await travel(0.1)
		Input.action_release(key)
	Input.action_press("back")
	await travel(0.55)
	check(player.velocity.z>2.6,"reverse")
	Input.action_press("right")
	Input.action_press("run")
	await travel(0.55)
	check(player.velocity.z>3.8 and player.velocity.x>3.8,"diagonal")
	Input.action_release("run")
	await travel(0.35,true)
	check(absf(player.velocity.length()-player.WALK)<0.06,"orbit and walk")
	Input.action_release("right")
	Input.action_release("back")
	await travel(0.42)
	player.pivot.rotation.y=0
	player.position=Vector3(1.3,0,-1.25)
	Input.action_press("forward")
	Input.action_press("run")
	await travel(1.25)
	check(game.can_interact() and figure.weight<0.01,"blocked stride")
	game._open_relay()
	var pos: Vector3 = player.position
	await travel(0.25)
	check(pos.is_equal_approx(player.position) and not player.enabled,"modal input")
	Input.action_release("run")
	Input.action_release("forward")
	game._close_relay()
	await travel(0.25)
	check(player.enabled and figure.weight<0.01,"return")
	print(rate," Hz failures ",failures)
	quit(int(failures>0))
