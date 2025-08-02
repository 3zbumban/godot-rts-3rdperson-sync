extends Node3D

@onready var main_cam: Camera3D = $world_cam

var threeDraw = ThreeDraw.new()

signal clicked

func _ready() -> void:
	add_child(threeDraw)

func _cast_ray() -> Dictionary:
	var space_state = get_world_3d().direct_space_state
	var mouse_pos = get_viewport().get_mouse_position()
	var l = 150.00
	var origin = main_cam.project_ray_origin(mouse_pos)
	var dir = main_cam.project_ray_normal(mouse_pos)
	#var end = origin + main_cam.project_ray_normal(mouse_pos) * l
	var end = origin + dir * l
	var near_offset = 0.2
	origin += dir * near_offset
	
	var query = PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_areas = true
	var result = space_state.intersect_ray(query)
	return {'ray': result, 'origin': origin, 'dir': dir}
	
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if Input.is_action_pressed("click"):
			print("click")
			var result = _cast_ray()
			if result.ray:
				var ray = result.ray
				print(result)
				Global.debug_data["last_ray"] = ray
				var box = threeDraw.draw_box(ray.position)
				#var box_begin = threeDraw.draw_box(result.origin, Color.RED)
			
				var line = threeDraw.draw_thick_line(result.origin, ray.position, Color.YELLOW, 0.001)
				print(result.origin)
				self.get_tree().create_timer(5).timeout.connect(func ():
					box.queue_free()
					line.queue_free()
					#box_begin.queue_free()
					)
				self.add_child(box)
				#self.add_child(box_begin)
				
				self.add_child(line)
				clicked.emit(result)
			else:
				print("unable to cast a solid ray")

func _physics_process(delta: float) -> void:
	pass
