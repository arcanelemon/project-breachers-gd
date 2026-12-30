class_name MeleeParryProfile
extends Resource

## The flag used to denote whether riposte, or parry, cabapilities are enabled. 
@export var enabled: bool
## The time window in seconds where the 'x' component represents the start time of the parry window 
## and the 'y' component represents the end time of the pary window. If a hit is registered outside
## of this window, it is eligible for riposte.
@export var window: Vector2
@export var sound: AudioData
