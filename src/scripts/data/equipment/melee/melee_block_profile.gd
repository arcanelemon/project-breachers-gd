class_name MeleeBlockProfile
extends Resource

## The time in seconds after first executing a block before it becomes active
@export var windup_duration: float
## The time in seconds after first executing a block before it becomes active
@export var rest_duration: float
## The maximum time in seconds that 
@export var duration: float
@export_range(0, 180) var effective_angle: float
@export_range(0, 1) var chip_min: float
@export_range(0, 1) var chip_max: float
## The number of times 
@export var pips: int
@export var pip_regen_rate: float
## The time in seconds after block break has occured before another action can be executed.
@export var stagger_duration: float
@export var blocked_sound: AudioData
