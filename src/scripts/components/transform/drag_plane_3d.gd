@tool
class_name DragPlane3D
extends Node3D

@export var size: Vector2 # TODO: revisit me! Godot's native Plane extends infinte bounds. Setting a size constraint could be useful but means we can no longer rely soley on the Plane.
@export var normal: Vector3 = Vector3.UP:
	get:
		return normal
	set(value):
		normal = value.normalized()

@export var draw_debug: bool
@export var debug_color: Color = Color(Color.CYAN, 0.1)

var plane: Plane:
	get:
		return Plane(normal)

var global_plane: Plane:
	get:
		return Plane(global_transform.basis * normal, global_position)

func _process(delta: float) -> void:
	if draw_debug:
		DebugDraw3D.draw_arrow(global_position, global_position + normal, debug_color, 0.5, true, delta)
		DebugDraw3D.draw_plane(global_plane, debug_color, Vector3(INF, INF, INF), delta)
