class_name VectorUtils

static func normal(T: Vector3, B: Vector3) -> Vector3:
	var t: Vector3 = T.normalized()
	var b: Vector3 = B.normalized()
	return b.cross(t).normalized()

static func orthagonal(a: Vector3, b: Vector3) -> Vector3:
	return a.cross(b).normalized()

static func scale_axis(vector: Vector3, axis: Vector3, stregth: float) -> Vector3:
	var parallel: Vector3 = axis * vector.dot(axis)
	var perpandicular: Vector3 = vector - parallel
	return perpandicular + stregth *  parallel
