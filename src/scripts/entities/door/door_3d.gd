class_name Door3D extends RigidBody3D

signal opened
signal closed
signal latched
signal latch_break

@export_group("Hinge")
@export var hinge_axis: Types.Axis3D = Types.Axis3D.Y
@export var hinge_stiffness: float = 5.0
@export var hinge_dampening: float = 1.0
@export_enum("+Positive", "-Negative") var hinge_direction: int = 0

@export_group("Targets")
@export_range(0, 180) var open_target: float = 90.0
@export var latch_enabled: bool = true
@export_range(0, 180) var latch_target: float = 1.0
@export var latch_break_threshold: float
@export var latch_break_force: float

enum State {
	CLOSE,
	OPEN,
	LATCHED,
}

var _state: State
var _is_active: bool
var _target_angle: float

# todo: should i rename this?
func toggle(source: Node3D) -> void:
	if _state == State.OPEN:
		_do_close()
	else:
		_do_open(source.global_position)

func _ready() -> void:
	match hinge_axis:
		Types.Axis3D.X:
			axis_lock_angular_y = true
			axis_lock_angular_z = true
		Types.Axis3D.Y:
			axis_lock_angular_x = true
			axis_lock_angular_z = true
		Types.Axis3D.Z:
			axis_lock_angular_x = true
			axis_lock_angular_y = true
	
	axis_lock_linear_x = true
	axis_lock_linear_y = true
	axis_lock_linear_z = true
	center_of_mass = Vector3(0, 0, 0)
	center_of_mass_mode = CENTER_OF_MASS_MODE_CUSTOM
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	contact_monitor = true
	max_contacts_reported = 3


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	
	var impulse: Vector3
	for i in state.get_contact_count():
		impulse += state.get_contact_impulse(i)
	
	_apply_impulse(state, impulse)
	_update_latch(state)
	_apply_angle_target(state)
	_apply_hinge_constraints(state)


func _do_open(source_origin: Vector3) -> void:
	var source_dir: Vector3 = (source_origin - global_position).normalized()
	var perpandicular: Vector3
	match hinge_axis:
		Types.Axis3D.X:
			perpandicular = global_transform.basis * -Vector3.FORWARD
		Types.Axis3D.Y:
			perpandicular = global_transform.basis * -Vector3.RIGHT
		Types.Axis3D.Z:
			perpandicular = global_transform.basis * -Vector3.UP
	perpandicular += -2 * perpandicular * hinge_direction # invert based on direction
	var dot: float = source_dir.dot(global_transform.basis * perpandicular)
	
	var sign: float = 1 if dot > 0 else -1
	_target_angle = open_target * sign
	_is_active = true
	_update_state(State.OPEN)

func _do_close()-> void:
	_target_angle = 0
	_is_active = true
	_update_state(State.CLOSE)

func _apply_impulse(state: PhysicsDirectBodyState3D, impulse: Vector3) -> void:
	if _state == State.LATCHED and impulse.length() > latch_break_threshold:
		freeze = false
		sleeping = false
		_is_active = false
		latch_enabled = false
		_state = State.OPEN
		latch_break.emit()
		state.apply_torque(impulse.normalized() * latch_break_force)
	
	elif _state != State.LATCHED:
		state.apply_torque_impulse(impulse)

func _update_latch(state: PhysicsDirectBodyState3D) -> void:
	if !latch_enabled:
		return
		
	if _state == State.CLOSE and abs(_get_curr_angle()) <= latch_target:
		_snap_to_angle(state, 0)
		_update_state(State.LATCHED)

func _update_state(state: State) -> void:
	if state == _state:
		return
	
	_state = state
	if state == State.OPEN:
		_on_open()
	elif state == State.CLOSE:
		_on_close()
	elif state == State.LATCHED:
		_on_latch()

func _apply_angle_target(state: PhysicsDirectBodyState3D) -> void:
	if not _is_active:
		return
	
	if _state == State.LATCHED:
		return
	
	var theta: float = _get_curr_angle()
	var delta: float = _target_angle - theta
	var diff: float = fmod(deg_to_rad(delta) + PI, TAU) - PI
	
	var axis_world: Vector3
	match hinge_axis:
		Types.Axis3D.X:
			axis_world = global_basis.x
		Types.Axis3D.Y:
			axis_world = global_basis.y
		Types.Axis3D.Z:
			axis_world = global_basis.z
	
	var vel: float = state.angular_velocity.dot(axis_world)
	var tau: float = Physics.Springs.spring_damper(hinge_stiffness, diff, hinge_dampening, vel)
	state.apply_torque(axis_world * tau)

func _apply_hinge_constraints(state: PhysicsDirectBodyState3D) -> void:
	pass
	#var theta: float = _get_curr_angle()
	#if theta > hinge_upper_limit or theta < hinge_lower_limit:
		#theta = clamp(theta, hinge_lower_limit, hinge_upper_limit)
		#_snap_to_angle(state, theta)

func _get_curr_angle() -> float:
	match hinge_axis:
		Types.Axis3D.X:
			return rotation_degrees.x
		Types.Axis3D.Y:
			return rotation_degrees.y
		Types.Axis3D.Z:
			return rotation_degrees.z
	return 0

func _snap_to_angle(state: PhysicsDirectBodyState3D, theta: float) -> void:
	var rot: Vector3
	match hinge_axis:
		Types.Axis3D.X:
			rot = global_basis.x
		Types.Axis3D.Y:
			rot = global_basis.y
		Types.Axis3D.Z:
			rot = global_basis.z
	
	var rot_basis: Basis = Basis(rot, deg_to_rad(theta))
	var new_basis: Basis = rot_basis * global_basis
	var new_transform: Transform3D = state.transform
	new_transform.basis = new_basis
	state.transform = new_transform
	state.angular_velocity = Vector3.ZERO # kill angular velocity

func _on_open() -> void:
	freeze = false
	opened.emit()

func _on_close() -> void:
	freeze = false
	closed.emit()

func _on_latch() -> void:
	freeze = true
	_is_active = false
	latched.emit()


# todo: on collision (unless latched); unfreeze rb, stop manual rot

# todo: on interact 1; freeze rb, manual rot based on sign either open or close, toggle interact context

# todo: on interact 2; slam door open
