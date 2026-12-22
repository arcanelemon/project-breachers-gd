class_name PlayerAirState
extends PlayerMoveState

@export_group("Move")
@export var max_speed: float
@export var acceleration: float
@export_range(0, 1) var strafe_factor: float
@export_range(0, 1) var back_factor: float

var _move_dir: Vector2

func get_state_type() -> Types.MoveState:
	return Types.MoveState.AIRBORNE

func try_move(dir: Vector2) -> void:
	_move_dir = dir

func is_valid(motor: PlayerMotor) -> bool:
	return not motor.ground_probe.is_grounded

func enter(motor: PlayerMotor) -> void:
	pass

func update(motor: PlayerMotor, delta: float) -> void:
	var basis: Basis = _calc_rotate(motor)
	motor.apply_velocity_next_pass(_calc_move(motor.linear_velocity, basis, delta))

func _calc_rotate(motor: PlayerMotor) -> Basis:
	var yaw: float = motor.rotation.y
	return Basis(Vector3.UP, yaw)

func _calc_move(velocity: Vector3, basis: Basis, delta: float) -> Vector3:
	var strafe_axis: Vector3 = _move_dir.x * -basis.x
	var forward_axis: Vector3 = _move_dir.y * -basis.z
	var full_dir: Vector3 = (strafe_axis + forward_axis).normalized()
	
	# get dot product (projection) of velocity and target direction
	var dot: float = velocity.dot(full_dir)
	
	var a: float = acceleration
	if (dot + a > max_speed):
		a = max_speed - dot
	
	return (velocity + delta * a * full_dir)
	
