class_name SurfaceAudioSet
extends Resource

@export var surface_set: Dictionary[Types.Surface.Type, AudioDataSet]

func from_surface(surface_type: Types.Surface.Type) -> AudioData:
	if surface_set == null or not surface_set.has(surface_type):
		return
	
	return surface_set[surface_type].random()

func build(surface_type: Types.Surface.Type) -> AudioStreamPlayer3D:
	var data: AudioData = from_surface(surface_type)
	if data == null:
		return
	
	return data.build()
