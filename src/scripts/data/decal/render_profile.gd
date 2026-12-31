@abstract
class_name RenderProfile
extends Resource

enum RenderMode { DECAL, QUAD, }

@abstract
func get_render_mode() -> RenderMode

@abstract
func build(size: Vector2) -> Node3D

@abstract
func apply_tint(node: Node3D, color: Color) -> void
