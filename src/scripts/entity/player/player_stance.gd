class_name PlayerStance
extends Resource

@export var name: String

@export_group("Rules")
@export_enum("Any", "True", "False") var wants_crouch: int = 0
@export_enum("Any", "True", "False") var wants_walk: int = 0

@export_group("Profile")
@export var posture: PlayerPosture
@export var movement_modifier: PlayerMovementModifier

func ensure_subresources() -> void:
	if posture == null:
		posture = PlayerPosture.new()
	if movement_modifier == null:
		movement_modifier = PlayerMovementModifier.new()
