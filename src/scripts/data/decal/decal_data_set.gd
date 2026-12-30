class_name DecalDataSet
extends Resource

@export var decal_set: Array[DecalData] = []

func random() -> DecalData:
	if decal_set == null:
		return null
	
	return decal_set.pick_random()
