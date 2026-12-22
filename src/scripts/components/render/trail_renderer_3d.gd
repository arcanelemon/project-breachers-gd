@tool
class_name TrailRenderer3D
extends MeshInstance3D

@export var is_emitting: bool = true
@export var min_distance: float = 0.1:
	get:
		return min_distance
	set(value):
		min_distance = max(value, 0.0)
@export var lifetime: float = 0.1:
	get:
		return lifetime
	set(value):
		lifetime = max(value, 0.0)
@export_range(0, 32) var corner_vertices: int
@export_range(0, 32) var cap_vertices: int
@export var width: Curve
@export var color: GradientTexture2D # todo
@export var material: Material

@export_group("Debug")
@export var draw_debug: bool
@export var draw_color: Color = Color.MEDIUM_PURPLE
@export_tool_button("Play", "res://assets/icons/editor/play_icon.svg") var play: Callable = _on_play
@export_tool_button("Pause", "res://assets/icons/editor/pause_icon.svg") var pause: Callable = _on_pause  
@export_tool_button("Reset", "res://assets/icons/editor/reset_icon.svg") var reset: Callable = _on_reset 

var _count: int = 0
var _head: int = 0
var _points: Array[Vector3] = []
var _ages: Array[float] = []
var _total_length: float
var _segment_length: float
var _array_mesh: ArrayMesh
@onready var _prev_global_position: Vector3 = global_position

func _on_play() -> void:
	is_emitting = true

func _on_pause() -> void:
	is_emitting = false

func _on_reset() -> void:
	_count = 0
	_head = 0
	_total_length = 0
	_segment_length = 0
	_points = []
	_ages = []

func _process(delta: float) -> void:
	if not is_emitting or not visible:
		return
	
	var offset: Vector3 = _prev_global_position - global_position
	_prev_global_position = global_position
	
	_update_points(offset, delta)
	_draw_mesh(delta)

func _update_points(offset: Vector3, delta: float) -> void:
	var l: float = offset.length()
	_total_length += l
	_segment_length += l
	
	for i in range(_count):
		var idx: int = (_head + i) % _points.size()
		_points[idx] += offset
		_ages[idx] += delta
		
	while _count > 0 and _ages[_head] >= lifetime:
		_expire_point()
	
	if _segment_length >= min_distance:
		_segment_length = 0.0
		_create_point()

func _create_point() -> void:
	var point: Vector3 = global_position
	if _count == _points.size():
		_points.append(point)
		_ages.append(0.0)
	var idx: int = (_head + _count) % _points.size()
	_points[idx] = point
	_ages[idx] = 0.0
	_count += 1

func _expire_point() -> void:
	if _count <= 0:
		_head = 0
		return
	
	var expired: Vector3 = _points[_head]
	var next_idx: int = (_head + 1) % _points.size()
	var next: Vector3 = _points[next_idx] if _count > 1 else Vector3.ZERO
	_total_length = max(0.0, _total_length - (expired - next).length())
	
	_head = next_idx 
	_count -= 1

func _draw_mesh(delta: float) -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	if _count > 0:
		var l: float
		var end: int = _count - 1
		
		var view_point: Vector3 = Vector3.UP
		var viewport: Viewport = get_viewport()
		if viewport == null:
			return
		var camera: Camera3D = viewport.get_camera_3d()
		if camera != null:
			view_point = to_local(camera.global_position)
		for i in range(_count):
			
			var from_idx: int = (_head + i) % _points.size()
			var from: Vector3 = to_local(_points[from_idx])
			var to_idx: int = (_head + i + 1) % _points.size() 
			var to: Vector3 = to_local(_points[to_idx]  if i != end else global_position)
			
			var T: Vector3 = to - from
			var midpoint: Vector3 = (to + from) / 2
			var N: Vector3 = VectorUtils.orthagonal(T, midpoint, view_point)
			
			var l_tot: float = max(_total_length, 1e-6)
			var l_step: float = T.length()
			var f: float = 1 - (l / l_tot)
			var t: float = 1 - ((l + l_step) / l_tot)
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
			
			if i == _count - 1:
				MeshUtils.Draw.draw_cap(st, to, T, -N, cap_vertices, to_width, -PI/2, PI/2, to_col)
			#else:
				#draw_corner(st, from_to, to, iter[i+1], to_width)
				#pass
			
			if draw_debug:
				DebugDraw3D.draw_sphere(from, from_width / 2, draw_color, delta)

	if _array_mesh == null:
		_array_mesh = ArrayMesh.new()
		mesh = _array_mesh
	
	_array_mesh.clear_surfaces()
	st.commit(_array_mesh)
	if _array_mesh.get_surface_count() > 0:
		_array_mesh.surface_set_material(_array_mesh.get_surface_count() - 1, material)
