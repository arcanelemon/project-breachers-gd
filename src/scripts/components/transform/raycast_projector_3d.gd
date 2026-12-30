class_name RayCastProjector3D
extends RayCast3D

@export_enum("Process", "Physics Process") var update_mode: int

func _process(delta: float) -> void:
	if update_mode != 1:
		return
	
	force_raycast_update()
	_apply_transform()

func _physics_process(delta: float) -> void:
	if update_mode != 0:
		return
	
	_apply_transform()

func _apply_transform() -> void:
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
