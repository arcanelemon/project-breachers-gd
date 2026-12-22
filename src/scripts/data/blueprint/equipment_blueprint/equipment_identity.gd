class_name EquipmentIdentity
extends Resource

@export var name: String = ""
@export var icon: Texture2D
@export_multiline var description: String = ""
@export var tags: Array[Types.EquipTag] = []
@export var equip_slot: Types.EquipSlot
@export var flavor_text: String = ""
