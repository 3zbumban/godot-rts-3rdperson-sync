extends Control

@onready var console = $"."
@onready var vbox = $PanelContainer/MarginContainer/VBoxContainer



func _ready() -> void:
	print(Global.debug_data)
	pass
