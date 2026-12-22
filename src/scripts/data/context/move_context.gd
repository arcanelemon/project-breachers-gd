class_name MoveContext extends Resource

@export var position: Vector3
@export var global_position: Vector3
@export var linear_velocity: Vector3

@export var stance: Types.StanceType
@export var state: Types.MoveState

@export_group("Ground")
@export var is_grounded: bool
@export var ground_slope: float
@export var ground_normal: Vector3

@export_group("Gravity")
@export var gravity_enabled: bool = true
@export var gravity_scale: float = 1.0
@export var gravity_down: Vector3 = Vector3.DOWN
