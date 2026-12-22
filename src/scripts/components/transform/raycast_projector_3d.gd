class_name RayCastProjector3D
extends RayCast3D

@export var update_mode: Types.UpdateMode

func _process(delta: float) -> void:
	if update_mode != Types.UpdateMode.PROCESS:
		return
	
	force_raycast_update()
	_apply_transform()

func _physics_process(delta: float) -> void:
	if update_mode != Types.UpdateMode.PHYSICS_PROCESS:
		return
	
	_apply_transform()

func _apply_transform() -> void:
	var view_point: Vector3 = Vector3.ZERO
	var viewport: Viewport = get_viewport()
	if viewport != null:
		var camera: Camera3D = viewport.get_camera_3d()
		view_point = camera.global_position
	
	for each in get_children():
		var child: Node3D = each as Node3D
		if is_colliding() and child != null:
			child.visible = true
			child.global_position = get_collision_point()
			
			var view_tan: Vector3 = (global_position - get_collision_point()).normalized()
			var up = get_collision_normal().normalized()
			var right = up.cross(view_tan).normalized()
			var forward = right.cross(up).normalized()
			child.global_basis = Basis(right, up, -forward)
		else:
			child.visible = false
