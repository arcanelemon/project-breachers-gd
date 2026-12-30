class_name MeleeStrikeProfile
extends Resource

@export_group("Timing")
@export var strike_window: Vector2
@export var input_window: Vector2

@export_group("Effects")
@export var strike_sound: AudioData

@export_group("Animation")
@export var animation_name: String
@export var animation_playback_scale: float = 1.0
