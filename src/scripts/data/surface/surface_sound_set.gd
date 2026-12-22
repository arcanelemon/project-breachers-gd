class_name SurfaceSoundSet
extends SurfaceSet

func from_surface(surface_type: Types.SurfaceType) -> Sound:
	return super.from_surface(surface_type) as Sound
