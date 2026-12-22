class_name SurfaceSet
extends Resource

@export_group("Surfaces")
@export var default: Array[Resource] = []
@export var dirt: Array[Resource] = []
@export var wood: Array[Resource] = []
@export var metal: Array[Resource] = []
@export var body: Array[Resource] = []

func from_surface(surface_type: Types.SurfaceType) -> Resource:
	var matches: Array[Resource]
	match surface_type:
		Types.SurfaceType.DIRT:  
			matches = dirt
		Types.SurfaceType.WOOD:  
			matches =  wood
		Types.SurfaceType.METAL: 
			matches =  metal
		Types.SurfaceType.BODY: 
			matches =  body
		_:                       
			matches =  default
	if matches.is_empty():
		push_warning("SurfaceBucket: no items for surface type %s" % [surface_type])
		return null
	return matches.pick_random()
