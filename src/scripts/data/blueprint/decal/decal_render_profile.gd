@tool
class_name DecalRenderProfile
extends RenderProfile

@export var depth: float:
	set(v):
		depth = v
		emit_changed()
@export var texture: Texture:
	set(v):
		texture = v
		emit_changed()

func get_render_mode() -> RenderMode:
	return RenderMode.DECAL

func apply_tint(node: Node3D, color: Color) -> void:
	var decal := node as Decal
	if decal == null:
		push_error("expected type DecalRenderProfile; got: %s" % get_class())
		return
	decal.modulate = color

func build(size: Vector2) -> Decal:
	var decal: Decal = Decal.new()
	decal.size = Vector3(size.x, depth, size.y)
	decal.texture_albedo = texture
	return decal
