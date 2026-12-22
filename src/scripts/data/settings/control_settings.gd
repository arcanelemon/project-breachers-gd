class_name ControlSettings extends Resource

@export_group("General")
@export var aim_mode: Types.InputMode
@export var lean_mode: Types.InputMode
@export var crouch_mode: Types.InputMode
@export var walk_mode: Types.InputMode

@export_group("Keyboard & Mouse")
@export_range(1, 100, 1) var mouse_sensitivity_x: float
@export_range(1, 100, 1) var mouse_sensitivity_y: float
@export var mouse_invert_pitch: bool
@export var key_bindings: Array[KeyBinding]
