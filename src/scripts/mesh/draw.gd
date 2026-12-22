
# x2 ---- y2
# |        |
# x1 ---- y1
static func draw_quad(st: SurfaceTool, x1: Vector3, x2: Vector3, y1: Vector3, y2: Vector3, color_1: Color = Color.WHITE, color_2: Color = Color.WHITE) -> void:
	var u0: float = 0.0; var u1: float = 1.0;
	var v0: float = 0.0; var v1: float = 1.0;
	
	st.set_uv(Vector2(u0, v0)); st.set_color(color_1); st.add_vertex(x1)
	st.set_uv(Vector2(u0, v1)); st.set_color(color_1); st.add_vertex(x2)
	st.set_uv(Vector2(u1, v1)); st.set_color(color_2); st.add_vertex(y2)
	
	st.set_uv(Vector2(u0, v0)); st.set_color(color_1); st.add_vertex(x1)
	st.set_uv(Vector2(u1, v1)); st.set_color(color_2); st.add_vertex(y2)
	st.set_uv(Vector2(u1, v0)); st.set_color(color_2); st.add_vertex(y1)

static func draw_cap(st: SurfaceTool, from: Vector3, T: Vector3, N: Vector3, sides: int, \
	radius: float, bound_min: float = 0, bound_max: float = 2*PI, color: Color = Color.WHITE):
	
	var prev: Vector3
	for i in range(sides + 1):
		var angle: float = lerp(bound_min, bound_max, float(i) / float(sides))
		var rim: Vector3 = from + (T.normalized() * cos(angle) + N.normalized() * sin(angle)) * radius
		
		if i > 0:
			st.set_uv(Vector2(0.5, 0.5)); st.set_color(color); st.add_vertex(from)
			st.set_uv(Vector2(0.0, 0.0)); st.set_color(color); st.add_vertex(prev)
			st.set_uv(Vector2(1.0, 1.0)); st.set_color(color); st.add_vertex(rim)
		
		prev = rim

static func draw_cylinder(st: SurfaceTool, sides: int, radius: float, from: Vector3, to: Vector3, cap_top: bool, cap_bottom: bool, shade_type: MeshUtils.ShadeType) -> void:
	
	# calculate direction vectors
	var angle: float = TAU / sides
	var dir: Vector3 = from.direction_to(to)
	var axis: Vector3 = Vector3.UP if dir.abs() != Vector3.UP else Vector3.FORWARD
	var cross: Vector3 = axis.cross(dir).normalized()
	
	# build mesh
	for i in range(sides):
		var rad: float = deg_to_rad(angle * i)
		var N: Vector3 = cross.rotated(dir, rad)
		var offset: Vector3 = radius * N
	
		var u0: float = float(i) / float(sides); var v0: float = 0.0
		var u1: float = float(i + 1) / float(sides); var v1: float = 1.0
		
		var n0: Vector3 = cross.rotated(dir, angle * float(i))
		var n1: Vector3 = cross.rotated(dir, angle * float(i + 1))
		
		# build tris (counter-clock wise)
		# x0y1 ---- x1y1
 		# |         |
		# x0y0 ---- x1y0
		var x0y0: Vector3 = from + n0 * radius
		var x0y1: Vector3 = from + n1 * radius
		var x1y0: Vector3 = to + n0 * radius
		var x1y1: Vector3 = to + n1 * radius 
		
		# calculate face normals
		if shade_type == MeshUtils.ShadeType.FLAT: # a.k.a. face shading
			var fn0: Vector3 = (x0y1 - x0y0).cross(x1y1 - x0y0).normalized()
			var fn1: Vector3 = (x1y1 - x0y0).cross(x1y0 - x0y0).normalized()
			
			st.set_normal(fn0); st.set_uv2(Vector2(u0, v0)); st.add_vertex(x0y0)
			st.set_normal(fn0); st.set_uv2(Vector2(u1, v1)); st.add_vertex(x1y1)
			st.set_normal(fn0); st.set_uv2(Vector2(u0, v1)); st.add_vertex(x0y1)
			
			st.set_normal(fn1); st.set_uv2(Vector2(u0, v0)); st.add_vertex(x0y0)
			st.set_normal(fn1); st.set_uv2(Vector2(u1, v0)); st.add_vertex(x1y0)
			st.set_normal(fn1); st.set_uv2(Vector2(v1, v1)); st.add_vertex(x1y1)
		else: # a.k.a vertex shading
			st.set_normal(n0); st.set_uv2(Vector2(u0, v0)); st.add_vertex(x0y0)
			st.set_normal(n1); st.set_uv2(Vector2(u1, v1)); st.add_vertex(x1y1)
			st.set_normal(n1); st.set_uv2(Vector2(u0, v1)); st.add_vertex(x0y1)
			
			st.set_normal(n0); st.set_uv2(Vector2(u0, v0)); st.add_vertex(x0y0)
			st.set_normal(n0); st.set_uv2(Vector2(u1, v0)); st.add_vertex(x1y0)
			st.set_normal(n1); st.set_uv2(Vector2(v1, v1)); st.add_vertex(x1y1)
		
		if cap_top:
			st.set_normal(dir); st.set_uv2(Vector2(u0, v0)); st.add_vertex(x0y0)
			st.set_normal(dir); st.set_uv2(Vector2(u0, v0)); st.add_vertex(x0y1)
			st.set_normal(dir); st.set_uv2(Vector2(u0, v0)); st.add_vertex(from)
		
		if cap_bottom:
			st.set_normal(-dir); st.set_uv2(Vector2(u1, v1)); st.add_vertex(x1y0)
			st.set_normal(-dir); st.set_uv2(Vector2(u1, v1)); st.add_vertex(to)
			st.set_normal(-dir); st.set_uv2(Vector2(u1, v1)); st.add_vertex(x1y1)
