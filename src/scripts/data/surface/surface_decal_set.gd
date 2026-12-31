class_name SurfaceDecalSet
extends Resource

@export var surface_set: Dictionary[Types.Surface.Type, DecalDataSet]

func from_surface(surface_type: Types.Surface.Type) -> DecalData:
	if surface_set == null or not surface_set.has(surface_type):
		return
	
	return surface_set[surface_type].random()

func build(surface_type: Types.Surface.Type) -> Decal3D:
	var data: DecalData = from_surface(surface_type)
	if data == null:
		return
	
	return Decal3D.new(data)
