extends Node3D

@onready var aniPlayer = $AnimationPlayer
@onready var skeleton = $Armature/Skeleton3D
@onready var armature = $Armature

enum P_STATE {IDLE, WALKING}

var CURRENT_P_STATE = P_STATE.IDLE
var target_pos = null

func _set_walking():
	CURRENT_P_STATE = P_STATE.WALKING
	aniPlayer.play("Armature|mixamo_com|Layer0")
	Global.debug_data.P_STATE = CURRENT_P_STATE
	
func _set_idle():
	CURRENT_P_STATE = P_STATE.IDLE
	aniPlayer.stop()
	skeleton.reset_bone_poses()
	Global.debug_data.P_STATE = CURRENT_P_STATE

func _move(v):
	var pos = self.global_transform.origin
	var dest_pos = v.ray.position
	var direction = (dest_pos - global_transform.origin).normalized()
	print("move pos: %s dest_pos: %s dir: %s" % [pos, dest_pos, direction])
	#armature.rotate_object_local(armature.transform.basis.y.normalized(), 10)
	_set_walking()
	self.look_at(global_transform.origin * 2 - dest_pos, Vector3.UP)
	target_pos = dest_pos
	#self.
	#global_translate(direction * speed * delta)
	pass

func _physics_process(delta: float) -> void:
	if target_pos:
		var to_target = target_pos - global_transform.origin
		var speed = 1
		if to_target.length() <= speed * delta:
			global_transform.origin = target_pos
			target_pos = null  # stop moving
			_set_idle()
		else:
			var direction = to_target.normalized()
			global_translate(direction * speed * delta)

func _ready() -> void:
	_set_idle()
	pass
	#aniPlayer.play("Armature|mixamo_com|Layer0")

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if Input.is_action_pressed("move"):
			print("move")
			print(Global.debug_data)
			if CURRENT_P_STATE == P_STATE.IDLE:
				_set_walking()
			else:
				_set_idle()

func _on_world_clicked(args) -> void:
	_move(args) # Replace with function body.
