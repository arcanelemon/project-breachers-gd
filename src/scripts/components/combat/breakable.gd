@tool
class_name Breakable
extends Node

@export_tool_button("Reset", "Callable") var reset_button = destroy
@export_tool_button("Destroy", "Callable") var destroy_button = destroy


func destroy() -> void:
	pass
