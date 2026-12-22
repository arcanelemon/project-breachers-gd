class_name FollowerTransform3D extends Node3D

signal target_changed(target: Node3D) # todo

@export var target: Node3D # todo: calc offsets on change
@export var shrink_constant: float = 10
@export var dampen: float # todo: spring dampen
@export var use_global_coord: bool = true

@export_group("Update")
@export var _position: bool = true
@export var maintain_position_offset: bool =  false # todo: calc on toggle
@export var _rotation: bool = true
@export var maintain_rotation_offset: bool = false # todo: calc on toggle
@export var _scale: bool = true

var _position_offset: Vector3
var _rotation_offset: Quaternion

func _ready() -> void:
	if maintain_position_offset:
		_position_offset = global_position - target.global_position
	if maintain_rotation_offset:
		var q_to: Quaternion = target.global_basis.get_rotation_quaternion()
		var q_from: Quaternion = global_basis.get_rotation_quaternion()
		_rotation_offset = q_from - q_to
		

func _process(delta: float) -> void:
	if target == null:
		return
	
	var t: float = 1.0 - exp(-shrink_constant * delta)
	if use_global_coord:
		_apply_global(t)
	else:
		_apply_local(t)

func _apply_global(t: float):
	if _position:
		global_position = global_position.lerp(target.global_position + _position_offset, t)
	if _rotation:
		var q_to: Quaternion = target.global_basis.get_rotation_quaternion()
		var q_from: Quaternion = global_basis.get_rotation_quaternion()
		var q: Quaternion = q_from.slerp(q_to + _rotation_offset, t)
		var tr: Transform3D = global_transform
		tr.basis = Basis(q)
		global_transform = tr
	if _scale:
		scale = scale.lerp(target.scale, t)
	
func _apply_local(t: float):
	if _position:
		position = position.lerp(target.position + _position_offset, t)
	if _rotation:
		var q_to: Quaternion = target.basis.get_rotation_quaternion()
		var q_from: Quaternion = basis.get_rotation_quaternion()
		var q: Quaternion = q_from.slerp(q_to + _rotation_offset, t)
		var tr: Transform3D = transform
		tr.basis = Basis(q)
		transform = tr
	if _scale:
		scale = scale.lerp(target.scale, t)
