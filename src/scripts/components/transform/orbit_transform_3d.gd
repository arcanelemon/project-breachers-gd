class_name OrbitTransform3D
extends Node3D

@export var target: Node3D
@export var speed: float
@export var rotate_plus: Key 
@export var rotate_minus: Key

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		event.keycode
