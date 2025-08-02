extends Node3D

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("quit"):
		self.get_tree().quit(0)
	pass
