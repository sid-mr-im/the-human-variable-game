extends CharacterBody3D

const WALK := 2.65
const RUN := 5.6
const LOW := -1.02
const HIGH := 0.52
@onready var pivot: Node3D = $Pivot
@onready var arm: SpringArm3D = $Pivot/Arm
@onready var camera: Camera3D = $Pivot/Arm/Camera
@onready var figure := $Figure
var enabled := false
var indoor := false
var follow_distance := 3.36


func _ready() -> void:
	arm.add_excluded_object(get_rid())
	floor_snap_length = 0.16


func _process(delta: float) -> void:
	# Retract immediately on obstruction. Only the return to full distance eases.
	if indoor:
		return
	var safe := arm.get_hit_length()
	if safe <= 0.0 and not enabled:
		return
	follow_distance = minf(safe,lerpf(follow_distance,safe,1.0-exp(-15.0*delta)))
	camera.position.z = follow_distance
	figure.visible = follow_distance > 0.61


func look(motion: Vector2) -> void:
	if not enabled:
		return
	pivot.rotation.y -= motion.x * 0.0025
	arm.rotation.x = clampf(arm.rotation.x - motion.y * 0.0025, LOW, HIGH)


func _physics_process(delta: float) -> void:
	if not enabled:
		velocity = Vector3.ZERO
		return
	var input := Input.get_vector("left", "right", "forward", "back")
	var direction := pivot.basis * Vector3(input.x,0,input.y)
	var speed := RUN if Input.is_action_pressed("run") else WALK
	var accel := 19.0 if direction.is_zero_approx() else 14.0
	if not direction.is_zero_approx():
		var yaw := atan2(-direction.x,-direction.z)
		figure.rotation.y = rotate_toward(figure.rotation.y,yaw,delta*10.0)
		# Brake into reversals before accelerating in the new direction.
		speed *= smoothstep(-0.25,0.93,cos(yaw-figure.rotation.y))
	var horizontal := Vector3(velocity.x,0,velocity.z).move_toward(direction*speed, delta*accel)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	if not is_on_floor():
		velocity.y -= 19.6*delta
	move_and_slide()
	var actual := get_real_velocity()
	figure.animate(Vector2(actual.x,actual.z).length(),delta)
