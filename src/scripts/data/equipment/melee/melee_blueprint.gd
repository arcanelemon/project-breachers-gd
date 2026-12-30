class_name MeleeBlueprint
extends EquipmentBlueprint

@export_group("Actions")
@export var attack_profile: MeleeAttackProfile
@export var block_profile: MeleeBlockProfile
@export var parry_profile: MeleeParryProfile

@export_group("Hit")
@export var hit_sounds: SurfaceAudioSet
@export var hit_decals: SurfaceDecalSet
