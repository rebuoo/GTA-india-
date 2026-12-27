extends CharacterBody3D

@export var acceleration := 24.0
@export var max_speed := 48.0
@export var steering_speed := 7.5
var throttle := 0.0
var steering := 0.0
var current_speed := 0.0
var crashed := false

func _physics_process(delta: float) -> void:
	if crashed:
		current_speed = move_toward(current_speed, 0.0, acceleration * 2.0 * delta)
	else:
		var drive := throttle
		if Input.is_action_pressed("accelerate"):
			drive = 1.0
		if Input.is_action_pressed("brake"):
			drive = -0.8
		current_speed = clampf(current_speed + drive * acceleration * delta, 0.0, max_speed)
		if drive == 0.0:
			current_speed = move_toward(current_speed, 10.0, 4.0 * delta)
	var steer_input := steering
	if Input.is_action_pressed("steer_left"):
		steer_input = -1.0
	if Input.is_action_pressed("steer_right"):
		steer_input = 1.0
	position.x = clampf(position.x + steer_input * steering_speed * delta * (0.5 + current_speed / max_speed), -5.2, 5.2)
	velocity = Vector3(0.0, -9.8, -current_speed)
	move_and_slide()
	rotation.z = lerpf(rotation.z, -steer_input * 0.12, delta * 5.0)
