class_name DragTransform3D
extends Node3D

@export_group("Drag")
@export var sensitivity: float = 1
@export var deadzone: float
@export_group("Inertia")
@export var inertia_enabled: bool
@export var inertia_dampening: float = 5
@export_group("Return")
@export var return_enabled: bool
@export var return_speed: float = 5
@export var return_delay: float = 1


@onready var _return_transform: Transform3D = transform

var _return_time: float
var _is_pressed: bool
var _drag_delta: Vector2

func _process(delta: float) -> void:
	if _is_dragging():
		_apply_drag(delta)
	elif _tick_return(delta):
		_apply_return(delta)
	elif inertia_enabled:
		_apply_inertia(delta)
	
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_is_pressed = event.pressed
	if event is InputEventMouseMotion and _is_pressed:
		_drag_delta += event.relative

func _is_dragging() -> bool:
	if not _is_pressed:
		return false
	
	if _drag_delta.length() <= max(deadzone, 0):
		return false
	
	_return_time = 0
	return true

func _calc_drag_velocity(delta: float) -> Vector2:
	return _drag_delta  * sensitivity * delta

func _tick_return(delta: float) -> bool:
	if not return_enabled:
		return false
	_return_time += delta
	return _return_time >= return_delay

func _apply_drag(delta: float) -> void:
	_rotate_viewport(_calc_drag_velocity(delta))
	_drag_delta = Vector2.ZERO 

func _apply_return(delta: float) -> void:
	var target: Quaternion = _return_transform.basis.get_rotation_quaternion()
	quaternion = quaternion.slerp(target, return_speed * delta)

func _apply_inertia(delta: float) -> void:
	_drag_delta = _drag_delta.lerp(Vector2.ZERO, inertia_dampening * delta)
	_rotate_viewport(_calc_drag_velocity(delta))

func _rotate_viewport(dir: Vector2) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null:
		return
	
	var up: Vector3 = camera.global_basis.x.normalized()
	var right: Vector3 = camera.global_basis.y.normalized()
	global_rotate(up, dir.y)
	global_rotate(right, dir.x)
	
