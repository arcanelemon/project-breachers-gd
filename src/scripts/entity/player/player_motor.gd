class_name PlayerMotor 
extends RigidBody3D

signal state_changed(state: Types.MoveState)
signal look_changed(delta: Vector2)

@export_group("States")
@export var default_state: int = 0
@export var state_root: NodePath = NodePath("States")

@export_group("Gravity")
@export var gravity_enabled: bool = true
@export var gravity_down: Vector3 = Vector3.DOWN

@export_group("Height")
@export var height_snappiness: float = 5.0:
	set(value):
		height_snappiness = max(value, 0.0)

@export_group("Collision")
@export var ground_probe: GroundProbe
@export var head_probe: HeadProbe
@export var collision_shape: CollisionShape3D

@export_group("Orientation")
@export var orientation: PlayerView

var active_state: PlayerMoveState

@onready var _collision_capsule: CapsuleShape3D = collision_shape.shape as CapsuleShape3D
@onready var _default_height: float = _collision_capsule.height
@onready var _height: float = _default_height
var _height_delta: float

var _wants_crouch: bool
var _wants_walk: bool

var wants_crouch: bool:
	get:
		return _wants_crouch
var wants_walk: bool:
	get:
		return _wants_walk

var _enqueued_velocity: Vector3
var _state_list: Array[PlayerMoveState] = [ ]

func try_look(delta: Vector2) -> void:
	if active_state != null:
		active_state.try_look(delta)

func try_move(dir: Vector2) -> void:
	if active_state != null:
		active_state.try_move(dir)

func try_crouch(wants_crouch: bool) -> void:
	_wants_crouch = wants_crouch

func try_walk(wants_walk: bool) -> void:
	_wants_walk = wants_walk

func get_default_height() -> float:
	return _default_height

func get_current_height() -> float:
	return _collision_capsule.height

func apply_height_next_pass(desired_height: float) -> void:
	_height = desired_height

func try_navigate() -> void:
	pass

func apply_velocity_next_pass(velocity: Vector3) -> void:
	_enqueued_velocity = velocity

func _ready() -> void:
	_cache_states()
	_set_default_state()
	_enqueued_velocity = linear_velocity
	if active_state != null:
		state_changed.emit(active_state.get_state_type())
		_bind_state_signals(active_state)

func _physics_process(delta: float) -> void:
	_enqueued_velocity = Vector3.ZERO
	if ground_probe != null:
		ground_probe.update_state()
	if head_probe != null:
		head_probe.update_state()
	_resolve_state()
	_resolve_height(delta)
	
	if active_state != null:
		active_state.update(self, delta)

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:

	var linear_velocity: Vector3 = _enqueued_velocity
	if gravity_enabled:
		linear_velocity -= state.step * state.total_gravity * gravity_down
	state.linear_velocity = linear_velocity
	
	if !is_zero_approx(_height_delta):
		_apply_height(state)

func _resolve_state() -> void:
	if active_state != null and active_state.is_valid(self):
		return
	
	for state in _state_list:
		if state.is_valid(self):
			if active_state != null:
				var old_state: PlayerMoveState = active_state
				_unbind_state_signals(old_state)
				old_state.exit(self)
			active_state = state
			_bind_state_signals(active_state)
			active_state.enter(self)
			state_changed.emit(state)
			break
	
	# todo: no states are valid. what to do?

func _resolve_height(delta: float) -> void: 
	_height_delta = 0.0
	if not is_equal_approx(_collision_capsule.height, _height):
		var t: float = height_snappiness * delta
		var h: float = max(move_toward(_collision_capsule.height, _height, t), 2 * _collision_capsule.radius)
		
		if _height > _collision_capsule.height and head_probe != null and not head_probe.has_headspace:
				return
		
		_height_delta = h - _collision_capsule.height

func _apply_height(state: PhysicsDirectBodyState3D) -> void:
	_collision_capsule.height += _height_delta
	state.transform = state.transform.translated(Vector3.UP * _height_delta/2)
	_height_delta = 0
	
	# add half-extends + collision margin
	if ground_probe != null:
		ground_probe.target_position.y = - (_collision_capsule.height / 2)
	if head_probe != null:
		head_probe.target_position.y = _collision_capsule.height / 2

	
func _cache_states() -> void:
	_state_list.clear()
	var root: Node = _get_state_root()
	if root == null:
		return
	for child in root.get_children():
		var state: PlayerMoveState = child as PlayerMoveState
		if state == null:
			continue
		_state_list.append(state)

func _bind_state_signals(state: PlayerMoveState) -> void:
	if state == null:
		return
	if not state.look_requested.is_connected(_on_state_look_requested):
		state.look_requested.connect(_on_state_look_requested)

func _unbind_state_signals(state: PlayerMoveState) -> void:
	if state == null:
		return
	if state.look_requested.is_connected(_on_state_look_requested):
		state.look_requested.disconnect(_on_state_look_requested)

func _on_state_look_requested(delta: Vector2) -> void:
	look_changed.emit(delta)

func _get_state_root() -> Node:
	if state_root != NodePath("") and has_node(state_root):
		return get_node(state_root)
	if has_node("States"):
		return get_node("States")
	return null

func _set_default_state() -> void:
	if _state_list.size() <= default_state:
		active_state = null
		return
	active_state = _state_list[default_state]
