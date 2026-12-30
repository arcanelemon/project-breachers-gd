class_name SurfaceAudioSet
extends SurfaceSet

func from_surface(surface_type: Types.SurfaceType) -> AudioData:
	return super.from_surface(surface_type) as AudioData
