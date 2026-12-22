class_name SurfaceDecalEffectSet
extends SurfaceSet

func from_surface(surface_type: Types.SurfaceType) -> DecalEffectBlueprint:
	return super.from_surface(surface_type) as DecalEffectBlueprint

func build(surface_type: Types.SurfaceType) -> DecalEffect:
	var blueprint: DecalEffectBlueprint = from_surface(surface_type)
	return DecalEffect.new(blueprint)
