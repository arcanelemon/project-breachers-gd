class_name Impulse
extends RayCast3D

signal hit(body: Node3D)

@export var force: float
@export var destroy_on_hit: bool

func _physics_process(delta: float) -> void:
	if is_colliding():
		var dir := (get_collision_point() - global_position).normalized()
		var collider := get_collider()
		if collider is RigidBody3D:
			var force := Vector3.ONE * force
			collider.add_force(force, dir)
		elif collider is PhysicsBody3D:
			var force := dir * force
			collider.apply_impulse(force, collider.global_position)
		hit.emit(collider)
		queue_free()
