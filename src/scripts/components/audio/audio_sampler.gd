class_name AudioSampler
extends Node3D

# todo: refactor map to Sound resource

@export_group("Playback")
@export_range(1, 100) var polyphony: int = 1

@export_group("SFX")
@export var audio_map: Dictionary[String, Sound] = {}

var _player_idx: int
var _players: Array[AudioStreamPlayer3D] = []


func play(key: String):
	
	if _players.size() < polyphony:
		var new_player: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		add_child(new_player)
		_players.append(new_player)
	
	_player_idx += 1
	_player_idx %= polyphony
	var player: AudioStreamPlayer3D = _players[_player_idx]
	player.stop()
	
	var sound: Sound = audio_map[key]
	player.stream = sound.audio_stream
	player.pitch_scale = randf_range(sound.pitch_range.x, sound.pitch_range.y)
	player.volume_db = randf_range(sound.volume_range.x, sound.volume_range.y)
	player.play()

func play_random():
	var n := randi_range(0, len(audio_map))
	var i: int
	for key in audio_map:
		if i == n:
			play(key)
			return
		i += 1
