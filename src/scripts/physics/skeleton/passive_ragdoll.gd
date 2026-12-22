@tool
class_name PassiveRagdoll
extends Skeleton3D
## A brief description of the class's role and functionality.
##
## The description of the script, what it can do,
## and any further detail.
##
## @tutorial:             https://example.com/tutorial_1
## @tutorial(Tutorial 2): https://example.com/tutorial_2
## @experimental


##
@export var play_on_awake: bool = true
##
@export var is_active: bool:
	get:
		return is_active
	set(value):
		is_active = value
		if is_active:
			physical_bones_start_simulation()
		else:
			physical_bones_stop_simulation()

##
@export_group("Baking")
##
@export var enable_baking: bool
##
@export var bake_threshold: float
##
@export_range(0, 120, 1, "or_greater") var bake_time: int = 120
##
@export_tool_button("Bake", "res://assets/editor/bake.svg") var bake: Callable = _bake


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	if play_on_awake:
		is_active = true

func _process(delta: float) -> void:
	pass

## todo
##
func _bake() -> void:
	pass
