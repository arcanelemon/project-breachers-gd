
class Surface:
	enum Type {
		DEFAULT,
		DIRT,
		WOOD,
		GRAVEL,
		CARPET,
		METAL,
		SNOW,
		WATER,
		BODY,
	}
	
	const _names: Dictionary[Type, String] = {
		Type.DEFAULT: "default",
		Type.DIRT: "dirt",
		Type.WOOD: "wood",
		Type.GRAVEL: "gravel",
		Type.CARPET: "carpet",
		Type.METAL: "metal",
		Type.SNOW: "snow",
		Type.WATER: "water",
		Type.BODY: "body",
	}

	static func name(type: Type) -> String:
		return _names[type]

	static func from_string(name: String) -> Type:
		return Type.get(name.to_upper(), Type.DEFAULT) as Type
	
