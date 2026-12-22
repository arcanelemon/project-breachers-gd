extends Node

@onready var default_accessability_settings: AccessabilitySettings = load("res://assets/data/settings/default_accessability_settings.tres")
@onready var default_audio_settings: AudioSettings = load("res://assets/data/settings/default_audio_settings.tres")
@onready var default_gameplay_settings: GameplaySettings = load("res://assets/data/settings/default_gameplay_settings.tres") 
@onready var default_graphics_settings: GraphicsSettings = load("res://assets/data/settings/default_graphics_settings.tres")
@onready var default_control_settings: ControlSettings = load("res://assets/data/settings/default_control_settings.tres")

var accessability_settings: AccessabilitySettings
var audio_settings: AudioSettings
var gameplay_settings: GameplaySettings
var graphics_settings: GraphicsSettings
var control_settings: ControlSettings

func _ready() -> void:
	accessability_settings = default_accessability_settings.duplicate(true)
	audio_settings = default_audio_settings.duplicate(true)
	gameplay_settings = default_gameplay_settings.duplicate(true)
	graphics_settings = default_graphics_settings.duplicate(true)
	control_settings = default_control_settings.duplicate(true)
	
	 # todo: this is a cheap way to ensure proper screen size when testing. repass when settings have been expanded
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	DisplayServer.window_set_size(Vector2(2560, 1440))
