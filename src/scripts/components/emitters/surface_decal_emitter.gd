@icon("res://assets/icons/editor/footprint_decal_emitter.svg")
class_name FootprintDecalEmitter
extends Node3D


# todo: this class really doesn't have anything to do with footprints, consider renaming.
@export var is_emitting: bool
@export var decal_set: SurfaceDecalEffectSet
@export var foot_probe: RayCast3D

var _footprints: Dictionary[int, Decal] = {}

func emit() -> void:
	if foot_probe == null:
		push_error("foot_probe is null")
		return
	
	if not foot_probe.is_colliding():
		return
	
	foot_probe.get_collider()
	
	var surface_type: Types.SurfaceType
	# todo: query surface type
	var decal: Node3D = decal_set.build(surface_type)
	if decal == null:
		return
	
	var parent: Node = foot_probe.get_collider()
	
	parent.add_child(decal)
	decal.global_position = foot_probe.get_collision_point()
	decal.rotation_degrees = rotation_degrees
