class_name SurfaceAudioSet
extends Resource

@export var surface_set: Dictionary[Types.SurfaceType, AudioDataSet]

func from_surface(surface_type: Types.SurfaceType) -> AudioData:
	if surface_type not in surface_set:
		push_warning("No items for surface type %s" % [surface_type])
		return null
	
	return surface_set[surface_type].random()
