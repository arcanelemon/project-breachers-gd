class_name PlayerMoveState
extends Node3D

signal look_requested(delta: Vector2)

func _resolve_stance(stances: Array[PlayerStance], motor: PlayerMotor) -> PlayerStance:
	if stances.is_empty():
		return null
	for stance in stances:
		if stance == null:
			continue
		if not _stance_matches(stance, motor):
			continue
		return stance
	return stances[0]

func _stance_matches(stance: PlayerStance, motor: PlayerMotor) -> bool:
	if stance == null:
		return false
	if not _match_rule(stance.wants_crouch, motor.wants_crouch):
		return false
	if not _match_rule(stance.wants_walk, motor.wants_walk):
		return false
	return true

func _match_rule(rule: int, value: bool) -> bool:
	if rule == 0:
		return true
	if rule == 1:
		return value
	return not value

func get_state_type() -> Types.MoveState:
	return Types.MoveState.AIRBORNE

func try_look(delta: Vector2) -> void:
	look_requested.emit(delta)

func try_move(dir: Vector2) -> void:
	pass

func is_valid(motor: PlayerMotor) -> bool:
	return true

func enter(motor: PlayerMotor) -> void:
	pass

func exit(motor: PlayerMotor) -> void:
	pass

func update(motor: PlayerMotor, delta: float) -> void:
	pass
