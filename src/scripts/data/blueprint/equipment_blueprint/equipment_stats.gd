class_name EquipmentStats
extends Resource

@export_group("Rules")
@export var equip_slot: Types.EquipSlot

@export_group("Penalties")
## 0 = no movement penalty, 1 = maximum movement penalty
@export_range(0.0, 1.0) var move_penalty: float = 0.0
## 0 = no handling penalty, 1 = maximum handling penalty
@export_range(0.0, 1.0) var handle_penalty: float = 0.0
