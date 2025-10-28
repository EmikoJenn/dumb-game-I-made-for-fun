extends CharacterBody3D


const SPEED = 5.0
const JUMP_VELOCITY = 4.5

var double_press_time := 0.3
var time_since_last_press := 0.0
var space_pressed_once := false
var is_flying := false
var gravity := -9.8
var character_velocity := Vector3.ZERO

func handle_double_jump(delta):
	if space_pressed_once:
		time_since_last_press += delta
		if time_since_last_press > double_press_time:
			# Too late — reset
			space_pressed_once = false
			time_since_last_press = 0.0

	if Input.is_action_just_pressed("ui_accept"): # default "Space" in Godot
		if space_pressed_once and time_since_last_press <= double_press_time:
			toggle_flight_mode()
			space_pressed_once = false
			time_since_last_press = 0.0
		else:
			space_pressed_once = true
			time_since_last_press = 0.0

func toggle_flight_mode():
	is_flying = !is_flying

func flight_mode_movement():
	if Input.is_action_pressed("ui_accept"):
		velocity.y = 5.0
	elif Input.is_action_pressed("ui_control"):
		velocity.y = -5.0
	else:
		velocity.y = 0.0

func walk_mode_movement(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

func _physics_process(delta: float) -> void:
	handle_double_jump(delta)
	
	# Make Camera Controller Match the Position of Player
	$Camera_Controller.position = lerp($Camera_Controller.position, position, 0.15 )
	if (Input.is_action_just_pressed("ui_cam_left")):
		$Camera_Controller.rotate_y(deg_to_rad(30))
	if (Input.is_action_just_pressed("ui_cam_right")):
		$Camera_Controller.rotate_y(-deg_to_rad(30))
	
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction = ($Camera_Controller.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	if (is_flying):
		flight_mode_movement()
	else:
		walk_mode_movement(delta)
	
	move_and_slide()
