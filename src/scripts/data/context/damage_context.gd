class_name DamageContext 
extends Resource

@export_group("General")
@export var damage_amount: float
@export var damange_source: String
@export var damage_icon: Texture2D

@export_group("Collision")
@export var hit_point: Vector3
@export var hit_normal: Vector3

@export_group("Destruction")
## The destruction factor wherein greater values translate to a greater level of physical destruction
## on "soft" destructables, i.e. entities that can be destroyed via sustained damage.
@export_range(0, 100) var destruction: float

@export_group("Effects")
@export var status_effects: Array[StatusEffect]
@export var impulse: ImpulseContext
