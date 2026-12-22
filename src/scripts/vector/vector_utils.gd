class_name VectorUtils

const Scaling = preload("res://src/scripts/vector/scaling.gd")

static func normal(T: Vector3, B: Vector3) -> Vector3:
	var t: Vector3 = T.normalized()
	var b: Vector3 = B.normalized()
	return b.cross(t).normalized()

static func orthagonal(from: Vector3, to: Vector3, T: Vector3) -> Vector3:
	var view_binormal: Vector3 = (to - from).normalized()
	return view_binormal.cross(T).normalized()
