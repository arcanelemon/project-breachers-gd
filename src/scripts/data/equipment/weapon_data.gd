class_name WeaponBlueprint # TODO: rename -> WeaponData
extends EquipmentBlueprint

@export var damage: int
@export var damage_falloff: Curve
@export_range(0.0, 1.0) var destruction: float
@export var destruction_fallof: Curve
@export var destruction_stencil: Dictionary[Types.SurfaceType, Texture2D]

@export_group("Fire")
@export_flags("Semi", "Auto", "Manual") var fire_modes
@export var rounds_per_minute: int

@export_group("Projectiles")
@export_enum("Hitscan", "Physics") var projectile_type
@export_range(0, 12) var projectile_count: int

@export_group("FX")
@export var fire_fx: PackedScene
