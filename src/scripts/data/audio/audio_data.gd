class_name AudioData
extends Resource

@export var audio_type: Types.AudioType
@export var volume_range: Vector2 = Vector2(1, 1)
@export var pitch_range: Vector2 = Vector2(1, 1)
@export var audio_stream: AudioStream

func build() -> AudioStreamPlayer3D: # TODO: revisit me! What about 2D players?
	var player: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	copy(player)
	return player

func copy(player: AudioStreamPlayer3D) -> void:
	player.stream = audio_stream
	player.pitch_scale = randf_range(pitch_range.x, pitch_range.y)
	player.volume_db = randf_range(volume_range.x, volume_range.y)
