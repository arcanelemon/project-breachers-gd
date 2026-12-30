class_name MeleeAttackProfile
extends Resource

@export var damage: float
@export_range(0, 1) var pips_damage: float
@export_range(0, 1) var destruction: float
@export var windup_duration: float 
@export var pattern: MeleePatternProfile
