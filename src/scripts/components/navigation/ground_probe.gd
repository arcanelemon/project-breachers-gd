class_name GroundProbe
extends ShapeCast3D

@export var slope_limit: float = 45.0

@export_group("Debug")
@export var is_grounded: bool
@export var slope_angle: float
@export var normal: Vector3

func _physics_process(delta: float) -> void:
	update_state()

func update_state() -> void:
	normal = Vector3.UP
	slope_angle = 0
	is_grounded = false
	for i in range(0, get_collision_count()):
		var cast_dir: Vector3 = (target_position - position).normalized()
		normal = get_collision_normal(i).normalized()
		if normal.dot(cast_dir) >= 0.0:
			continue
		
		slope_angle = rad_to_deg(normal.angle_to(Vector3.UP))
		if slope_angle <= slope_limit:
			is_grounded = true
			break
