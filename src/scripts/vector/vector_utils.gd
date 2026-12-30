class_name VectorUtils

const Scaling = preload("res://src/scripts/vector/scaling.gd")

static func normal(T: Vector3, B: Vector3) -> Vector3:
	var t: Vector3 = T.normalized()
	var b: Vector3 = B.normalized()
	return b.cross(t).normalized()

static func orthagonal(a: Vector3, b: Vector3) -> Vector3:
	return a.cross(b).normalized()
