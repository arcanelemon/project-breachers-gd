class_name PlayerGroundState
extends PlayerMoveState

@export_group("Move")
@export var max_speed: float
@export var acceleration: float
@export var deceleration: float
@export_range(0, 1) var strafe_factor: float
@export_range(0, 1) var back_factor: float

@export_group("Stance")
@export var stances: Array[PlayerStance] = [ ]

#@export_group("Step")
#@export var step_depth_probe: RayCast3D
#@export var step_height_probe: RayCast3D

var _move_dir: Vector2

func get_state_type() -> Types.MoveState:
	return Types.MoveState.GROUNDED

func try_move(dir: Vector2) -> void:
	_move_dir = dir

func is_valid(motor: PlayerMotor) -> bool:
	return motor.ground_probe.is_grounded

func enter(motor: PlayerMotor) -> void:
	pass

func update(motor: PlayerMotor, delta: float) -> void:
	var basis: Basis = _calc_rotate(motor)
	var stance: PlayerStance = _resolve_stance(stances, motor)
	motor.apply_velocity_next_pass(_calc_move(motor.linear_velocity, basis, motor.ground_probe.normal, delta, stance))
	motor.apply_height_next_pass(_calc_height(motor, stance))

func _calc_rotate(motor: PlayerMotor) -> Basis:
	var yaw: float = motor.rotation.y
	return Basis(Vector3.UP, yaw)

func _calc_move(velocity: Vector3, basis: Basis, normal: Vector3, delta: float, stance: PlayerStance) -> Vector3:
	var move_mult: float = 1.0
	if stance != null:
		stance.ensure_subresources()
		move_mult = stance.movement_modifier.speed_mult
	if _move_dir.length() <= 0.1:
		return velocity.lerp(Vector3.ZERO, delta * deceleration) * move_mult
	
	var strafe_axis: Vector3 = _move_dir.x * -basis.x
	var forward_axis: Vector3 = _move_dir.y * -basis.z
	var full_dir: Vector3 = (strafe_axis + forward_axis).normalized()
	
	# apply strafe factor
	full_dir = VectorUtils.Scaling.scale_axis(full_dir, strafe_axis, strafe_factor)
	
	if _move_dir.y < 0:
		# apply back factor
		full_dir = VectorUtils.Scaling.scale_axis(full_dir, forward_axis, back_factor)
	
	# project onto ground normal
	full_dir = full_dir.slide(normal)
		
	# set velocity
	var target_velocity: Vector3 = (max_speed * move_mult) * full_dir
	return velocity.lerp(target_velocity, delta * acceleration) * move_mult

func _calc_height(motor: PlayerMotor, stance: PlayerStance) -> float:
	var height_mult: float = 1.0
	if stance != null:
		stance.ensure_subresources()
		height_mult = stance.posture.height_mult
	var desired_height: float = motor.get_default_height() * height_mult
	if desired_height > motor.get_current_height() and motor.head_probe != null and not motor.head_probe.has_headspace:
		return motor.get_current_height()
	return desired_height
