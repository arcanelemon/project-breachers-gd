
static func scale_axis(vector: Vector3, axis: Vector3, stregth: float) -> Vector3:
	var parallel: Vector3 = axis * vector.dot(axis)
	var perpandicular: Vector3 = vector - parallel
	return perpandicular + stregth *  parallel
