extends CharacterBody3D

@onready var head: Node3D = $Head
@onready var spring_arm: SpringArm3D = $Head/SpringArm3D
@onready var camera: Camera3D = $Head/SpringArm3D/Camera3D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var skeleton: Skeleton3D = $Armature/Skeleton3D

var move_speed := 6.0
var jump_speed := 8.0
var mouse_sensitivity := 0.003
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

enum PlayerState { IDLE, WALKING, JUMPING, FALLING }
var state: PlayerState = PlayerState.IDLE
var camera_pitch := 0.0

var td := ThreeDraw.new()
var tcp := StreamPeerTCP.new()
var peer : StreamPeer = null
var is_connected := false
var input_vec := Vector3.ZERO

func _ready():
	var net_timer = Timer.new()
	net_timer.wait_time = 0.2
	net_timer.one_shot = false
	net_timer.timeout.connect(_send_to_server)
	self.add_child(net_timer)
	net_timer.start()
	
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	add_child(td)
	var config = ConfigFile.new()
	var cfg_err = config.load("res://config.cfg")
	
	if cfg_err != OK:
		self.get_tree().quit(-1)
	
	#print(config.get_sections())
	#print(config.get_section_keys("net"))
	var host = config.get_value("net", "host")
	var port = config.get_value("net", "port")
	
	print("host->%s port->%s" % [host, port])
	
	var err = tcp.connect_to_host(host, port)  # your server IP and port
	print("err %s ok-> %s" % [err, OK])
	if err == OK:
		print("is connected")
		is_connected = true
		#peer = tcp.get_stream_peer()

func _send_to_server():
	#print("send2server")
	_send_tcp_package("{\"x\": %s, \"y\": %s, \"z\": %s}" % [self.position.x, self.position.y, self.position.z])
	pass
	
func _send_tcp_package(data: String):
	if is_connected:
		tcp.poll()
	if is_connected and tcp.get_status() == StreamPeerTCP.STATUS_CONNECTED:
		#var pos = get_parent().global_transform.origin  # or wherever the position comes from
		#var input_vector = _get_input_vector()
		#var data = "%f,%f,%f\n" % [input_vector.x, input_vector.y, input_vector.z]
		var buffer = data.to_utf8_buffer()
		tcp.put_data(buffer)
		#print("connected")
	else:
		#print("not connected")
		pass

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		# Pitch (look up/down)
		Global.debug_data["mouse"] = event.relative
		#camera_pitch = clamp(camera_pitch - event.relative.y * mouse_sensitivity, deg_to_rad(-80), deg_to_rad(80))
		#head.rotation.x = camera_pitch

		# Yaw (look left/right) — rotate camera head, not body
		#head.rotate_y(-event.relative.x * mouse_sensitivity)

func _physics_process(delta):
	var line = td.draw_line(head.global_transform.origin, head.global_transform.origin + camera.global_rotation, Color.ORANGE_RED)
	var head := td.draw_box(head.position)
	td.child_and_rm_after_timeout([head, line])
	
	var move_vec = Vector3.ZERO
	input_vec = _get_input_vector()

	if input_vec != Vector3.ZERO:
		var cam_transform = head.global_transform

		var cam_forward = -cam_transform.basis.z
		var cam_right = cam_transform.basis.x

		cam_forward.y = 0
		cam_right.y = 0

		cam_forward = cam_forward.normalized()
		cam_right = cam_right.normalized()

		move_vec = (cam_forward * input_vec.z + cam_right * input_vec.x).normalized()

		velocity.x = move_vec.x * move_speed
		velocity.z = move_vec.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed)
		velocity.z = move_toward(velocity.z, 0, move_speed)

	# Gravity and Jump
	velocity.y -= gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_speed

	_update_state()
	_update_animation()
	move_and_slide()


func _get_input_vector() -> Vector3:
	var input := Vector3.ZERO
	if Input.is_action_pressed("up"):
		input.z += 1
	if Input.is_action_pressed("down"):
		input.z -= 1
	if Input.is_action_pressed("left"):
		input.x -= 1
	if Input.is_action_pressed("right"):
		input.x += 1
	return input.normalized()

func _update_state():
	if not is_on_floor():
		state = PlayerState.JUMPING if velocity.y > 0 else PlayerState.FALLING
	elif Vector3(velocity.x, 0, velocity.z).length() > 0.1:
		state = PlayerState.WALKING
	else:
		state = PlayerState.IDLE
	Global.debug_data["p_state"] = state

func _update_animation():
	match state:
		PlayerState.IDLE:
			if animation_player.is_playing():
				animation_player.stop()
			skeleton.reset_bone_poses()
		PlayerState.WALKING:
			# animation_player.play("walk")
			pass
		PlayerState.JUMPING:
			# animation_player.play("jump")
			pass
		PlayerState.FALLING:
			# animation_player.play("fall")
			pass

func _debug_line(vec: Vector3):
	var start := global_transform.origin
	var end := start + vec.normalized() * 2.5
	var line := td.draw_line(start, end, Color.YELLOW)
	td.child_and_rm_after_timeout([line])
