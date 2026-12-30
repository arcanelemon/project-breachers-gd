@tool
class_name LineRenderer3D
extends MeshInstance3D

# todo: add draggable handler per point when selected

@export var points: Array[Vector3] = [Vector3.ZERO, Vector3.DOWN]:
	set(value):
		if points == value:
			return
		points = value
		_calc_length()
		_draw_mesh()
@export_range(0, 32) var corner_vertices: int:
	set(value):
		if corner_vertices == value:
			return
		corner_vertices = value
		_draw_mesh()
@export_range(0, 32) var cap_vertices: int:
	set(value):
		if cap_vertices == value:
			return
		cap_vertices = value
		_draw_mesh()
@export var width: Curve:
	set(value):
		if width == value:
			return
		width = value
		_draw_mesh()
@export var color: GradientTexture2D:
	set(value):
		if color == value:
			return
		color = value
		_draw_mesh()
@export var material: Material:
	set(value):
		if material == value:
			return
		material = value
		if _array_mesh != null && _array_mesh.get_surface_count() > 0:
			_array_mesh.surface_set_material(_array_mesh.get_surface_count() - 1, material)

@export_group("Debug")
@export var draw_debug: bool
@export var draw_color: Color = Color.MEDIUM_PURPLE

var _length: float
var _array_mesh: ArrayMesh

func _ready() -> void:
	_calc_length()
	_draw_mesh()

func _process(delta: float) -> void:
	if not visible:
		return
	_draw_mesh()
	_draw_debug(delta)

func _calc_length() -> void:
	_length = 0.0
	for i in range(points.size() - 1):
		var from: Vector3 = points[i]
		var to: Vector3 = points[i + 1]
		var from_to: Vector3 = to - from
		_length += from_to.length()

func _draw_mesh() -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	var l: float
	var end: int = points.size() - 2
	var view_point: Vector3 = Vector3.UP
	var viewport: Viewport = get_viewport()
	if viewport == null:
		return
	var camera: Camera3D = viewport.get_camera_3d()
	if camera != null:
		view_point = to_local(camera.global_position)
	
	for i in range(points.size() - 1):
		
		var from: Vector3 = points[i]
		var to: Vector3 = points[i + 1]
		var midpoint: Vector3 = (to + from) / 2
		var T: Vector3 = (to - from).normalized()
		var V: Vector3 = (view_point - midpoint).normalized()
		var N: Vector3 = VectorUtils.orthagonal(V, T)
		
		
		var l_tot: float = max(_length, 1e-6)
		var l_step: float = T.length()
		var f: float = l / l_tot
		var t: float = (l + l_step) / l_tot
		l += l_step
		
		var from_width: float = 1.0
		var to_width: float = 1.0
		if width != null:
			from_width = width.sample(f)
			to_width = width.sample(t)
		
		var from_col: Color = Color.WHITE
		var to_col: Color = Color.WHITE
		if color != null:
			from_col = color.gradient.sample(f)
			to_col = color.gradient.sample(t)
		
		if i == 0:
			MeshUtils.Draw.draw_cap(st, from, -T, N, cap_vertices, from_width, -PI/2, PI/2, from_col)
		
		var x1: Vector3 = from - from_width * N
		var x2: Vector3 = from + from_width * N
		var y1: Vector3 = to - to_width * N
		var y2: Vector3 = to + to_width * N
		MeshUtils.Draw.draw_quad(st, x1, x2, y1, y2, from_col, to_col)
		
		if i == end:
			MeshUtils.Draw.draw_cap(st, to, T, -N, cap_vertices, to_width, -PI/2, PI/2, to_col)
		#else:
			#draw_corner(st, from_to, to, iter[i+1], to_width)
			#pass

	if _array_mesh == null:
		_array_mesh = ArrayMesh.new()
		mesh = _array_mesh
	
	_array_mesh.clear_surfaces()
	st.commit(_array_mesh)
	if _array_mesh.get_surface_count() > 0:
		_array_mesh.surface_set_material(_array_mesh.get_surface_count() - 1, material)

func _draw_debug(draw_time: float) -> void:
	if not draw_debug:
		return
	
	var l: float
	for i in range(points.size() - 1):
		
		var from: Vector3 = points[i]
		var to: Vector3 = points[i + 1]
		var from_to: Vector3 = to - from
		
		var radius: float = 0.5
		if width != null:
			var step: float = from_to.length()
			l += step
			
			var t: float = l / max(_length, 1e-6)
			radius = width.sample(t) / 2
		
		DebugDraw3D.draw_sphere(from + global_position, radius, draw_color, draw_time)
