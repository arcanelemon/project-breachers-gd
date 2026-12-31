@tool
class_name SurfaceDecalEmitter
extends SurfaceEmitter

@export var decal_set: SurfaceDecalSet
@export_tool_button("Emit") var _emit: Callable = emit


func _ready() -> void:
	if play_on_awake:
		emit()

func _spawn(surface_type: Types.Surface.Type) -> Node3D:
	if decal_set == null:
		push_error("decal_set is null")
		return
	return decal_set.build(surface_type)
