class_name InteractContext extends Resource

@export var name: String
@export_group("Tap")
@export var tap_action: InteractAction

@export_group("Hold")
@export var hold_time: float
@export var hold_progress: float
@export var hold_action: InteractAction
@export_subgroup("Decay")
@export var decay_enabled: bool
@export var decay_rate: float
