extends Camera3D

var look_speed := 0.005
var yaw := 0.0
var pitch := 0.0
var min_pitch := -80.0
var max_pitch := 80.0

signal move_camera(new_position)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var mouse_delta = Input.get_last_mouse_velocity()
	#if (Input.is_action_just_pressed("action_main")):
		#
	
	yaw -= mouse_delta.x * look_speed
	rotation_degrees.y = yaw
	
	pitch -= mouse_delta.y * look_speed
	pitch = clamp(pitch, min_pitch, max_pitch)
	rotation_degrees.x = pitch
