extends Camera3D

@onready var main_camera: Camera3D  = $"."
@onready var spring = $".."

var move_speed := 10.0
var zoom_speed := 1.0
var min_zoom := 2.0
var max_zoom := 50.0

func _physics_process(delta):
	var input_dir = Vector3.ZERO

	if Input.is_action_pressed("right"):
		input_dir.x += 1
	if Input.is_action_pressed("left"):
		input_dir.x -= 1
	if Input.is_action_pressed("up"):
		input_dir.z += 1
	if Input.is_action_pressed("down"):
		input_dir.z -= 1

	if input_dir != Vector3.ZERO:
		input_dir = input_dir.normalized()
		
		# Get flat camera directions (ignoring Y)
		var cam_right = main_camera.global_transform.basis.x
		var cam_forward = -main_camera.global_transform.basis.z  # z is backward in Godot
		
		# Project to XZ plane
		cam_right.y = 0
		cam_forward.y = 0
		cam_right = cam_right.normalized()
		cam_forward = cam_forward.normalized()

		# Combine based on input
		var move_vec = (cam_right * input_dir.x + cam_forward * input_dir.z).normalized()
		
		Global.debug_data["move_vec"] = move_vec

		global_translate(move_vec * move_speed * delta)

func _unhandled_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			var zoom_dir = -main_camera.global_transform.basis.z.normalized()
			var cam_pos = main_camera.global_transform.origin
			var target = spring.global_transform.origin

			# Compute current distance to target
			var dist = cam_pos.distance_to(target)

			# Update distance
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				dist = max(dist - zoom_speed, min_zoom)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				dist = min(dist + zoom_speed, max_zoom)

			# Set new position along camera forward vector
			cam_pos = target - zoom_dir * dist
			main_camera.global_transform.origin = cam_pos

			Global.debug_data["zoom_level"] = dist
