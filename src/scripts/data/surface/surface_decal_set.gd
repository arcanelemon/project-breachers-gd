class_name SurfaceDecalSet
extends SurfaceSet

func from_surface(surface_type: Types.SurfaceType) -> DecalData:
	return super.from_surface(surface_type) as DecalData

func build(surface_type: Types.SurfaceType) -> DecalEffect:
	var data: DecalData = from_surface(surface_type)
	return DecalEffect.new(data)
