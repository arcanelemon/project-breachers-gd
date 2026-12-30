class_name SurfaceDecalSet
extends Resource

@export var surface_set: Dictionary[Types.SurfaceType, DecalDataSet]

func from_surface(surface_type: Types.SurfaceType) -> DecalData:
	if surface_type not in surface_set:
		push_warning("No items for surface type %s" % [surface_type])
		return null
	
	return surface_set[surface_type].random()

func build(surface_type: Types.SurfaceType) -> Decal3D:
	var data: DecalData = from_surface(surface_type)
	return Decal3D.new(data)
