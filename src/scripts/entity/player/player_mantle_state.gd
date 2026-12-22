class_name PlayerMantleState
extends PlayerMoveState

@export var stances: Array[PlayerStance] = [ ]
@export var mantle_smoothing: float

func get_state_type() -> Types.MoveState:
	return Types.MoveState.MANTLING
