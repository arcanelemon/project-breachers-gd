class_name Explosion
extends Area3D

@export var force: float
@export var falloff: Curve

func _physics_process(delta: float) -> void:
	for body in get_overlapping_bodies():
		var dir := (body.global_position - global_position).normalized()
		if body is RigidBody3D:
			var force := Vector3.ONE * force
			body.add_force(force, dir)
		if body is PhysicalBone3D:
			var force := dir * force
			body.apply_impulse(force, body.global_position)
	#queue_free()
