class_name Entity extends Node3D

@export var display_name: String
@export var affiliation: Types.Affiliation 

# todo: treat each entity ID as a globally unique identifier (GUID) and register with lookup on instantiation
func get_entity_id() -> int:
	return get_instance_id()
