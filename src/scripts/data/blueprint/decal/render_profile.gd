@tool
class_name RenderProfile
extends Resource

enum RenderMode { DECAL, QUAD, }

func get_render_mode() -> RenderMode:
	push_error("not implemented")
	return -1 

func build(size: Vector2) -> Node3D:
	push_error("not implemented")
	return null

func apply_tint(node: Node3D, color: Color) -> void:
	push_error("not implemented")
