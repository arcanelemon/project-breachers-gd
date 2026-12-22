class_name HeadProbe
extends ShapeCast3D

@export var offset: float = 0.3

@export_group("Debug")
@export var has_headspace: bool

func _physics_process(delta: float) -> void:
	update_state()

func update_state() -> void:
	
	for each in get_children():
		var child: Node3D = each as Node3D
		if child == null:
			continue
		
		has_headspace = true
		var y: float = target_position.y 
		for i in range(get_collision_count()):
			var cast_dir: Vector3 = (target_position - position).normalized()
			var normal: Vector3 = get_collision_normal(i).normalized()
			if normal.dot(cast_dir)  <= 0.0:
				continue
			has_headspace = false
			y = to_local(get_collision_point(0)).y
			break
		
		child.position.y = y - offset
