class_name PlayerView
extends Node3D

@export_range(0, 90) var max_pitch: float = 85.0
@export_range(-90, 0) var min_pitch: float = -80.0
@export var motor: PlayerMotor

var yaw: float = 0.0:
	get:
		return yaw
	set(value):
		yaw = value
var pitch: float = 0.0:
	get:
		return pitch
	set(value):
		pitch = clamp(value, min_pitch, max_pitch)

func _ready() -> void:
	yaw = rotation_degrees.y
	pitch = rotation_degrees.x

func _process(delta: float) -> void:
	_apply_look()

func _apply_look() -> void:
	rotation_degrees = Vector3(pitch, yaw, 0.0)
	
func _on_look_changed(delta: Vector2) -> void:
	yaw += delta.x
	pitch += delta.y
