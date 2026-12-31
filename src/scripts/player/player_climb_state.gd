class_name PlayerClimbState
extends PlayerMoveState

@export var stances: Array[PlayerStance] = [ ]
@export var climb_speed: float;
@export var yaw_bound_enabled: bool;
@export_range(0, 180) var yaw_bound_angle: float;

func get_state_type() -> Types.MoveState:
	return Types.MoveState.CLIMBING
