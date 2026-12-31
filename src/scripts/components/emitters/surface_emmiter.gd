@abstract
class_name SurfaceEmitter
extends Node3D

@export var play_on_awake: bool
@export var surface_probe: RayCast3D


@abstract
func _spawn(surface_type: Types.Surface.Type) -> Node3D

func emit() -> void:
	if surface_probe == null:
		push_error("surface_probe is null")
		return
	
	if not surface_probe.is_colliding():
		return
	
	var col: Object = surface_probe.get_collider()
	
	# get_meta() prints an error when not found; as we support default surface types, this is a work around.
	var meta: Variant
	var meta_list: Array[Variant] = col.get_meta_list()
	var meta_idx: int = meta_list.find(Meta.SURFACE)
	if meta_idx >= 0:
		meta = col.get_meta(meta_list[meta_idx])
		
	
	var surface_type: Types.Surface.Type
	if meta is String: # terrain is attached to collider
		surface_type = Types.Surface.from_string(meta)
	elif meta is NodePath: # terrain points another node to perform a query
		pass # TODO: impelement me! Query terrain node; likely a splat map.
	else: # fallback to default
		surface_type = Types.Surface.Type.DEFAULT
	
	var emission: Node3D = _spawn(surface_type)
	if emission == null:
		return
	
	var parent: Node3D = surface_probe.get_collider()
	parent.add_child(emission)
	emission.global_position = surface_probe.get_collision_point()
	emission.rotation_degrees = rotation_degrees
