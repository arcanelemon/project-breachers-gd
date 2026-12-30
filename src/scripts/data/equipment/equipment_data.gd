class_name EquipmentBlueprint # TODO: rename -> EquipmentData
extends Resource

@export var identity: EquipmentIdentity
@export var stats: EquipmentStats

@export_group("Animation")
@export var animation_equip_playback_scale: float = 1.0
@export var animation_unequip_playback_scale: float = 1.0


## Build and returns the StatsProfile for this equipment for display on the UI/UX layer. Executing
## this method may proceess any property normalization and otherwise calculations that are necessary
## to populate its return.
func get_stats() -> void:
	push_error("not implemented")
