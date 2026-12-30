class_name AudioDataSet
extends Resource

@export var audio_set: Array[AudioData] = []

func random() -> AudioData:
	if audio_set == null:
		return null
	
	return audio_set.pick_random()
