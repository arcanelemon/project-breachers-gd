@tool
class_name SurfaceAudioEmitter
extends SurfaceEmitter

@export var audio_set: SurfaceAudioSet
@export_tool_button("Emit") var _emit: Callable = emit

func _ready() -> void:
	if play_on_awake:
		emit()

func _spawn(surface_type: Types.Surface.Type) -> Node3D:
	if audio_set == null:
		push_error("audio_set is null")
		return 
	
	var player: AudioStreamPlayer3D = audio_set.build(surface_type)
	if player == null:
		return
	
	player.finished.connect(player.queue_free) # finished is only triggered when the audio stream has stopped; this does not apply to looping audio.
	player.autoplay = true
	return player
