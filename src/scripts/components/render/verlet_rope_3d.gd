@tool
@icon("res://assets/icons/verlet_rope.png")
class_name VerletRope3D
extends MeshInstance3D

# Todo: organize
# Todo: external interactions
# 	- Area3D wind
# 	- Area3D gravity
# 	- World Collisions

signal frame_tick
signal property_changed(property: Dictionary)

# Todo: does this belong here?
signal bake_started
signal bake_finished

@export_group("Simulation")
@export var play_on_awake: bool  = true:
	set(value):
		play_on_awake = value
		property_changed.emit({"play_on_awake": value})
@export var segments: int = 8:
	set(value):
		if segments == value:
			return
		segments = value
		property_changed.emit({"segments": value})
		_set_simulation_properties({Physics.Verlet.Property.SEGMENTS: value})
@export_range(1, 32) var iterations: int = 16:
	set(value):
		if iterations == value:
			return
		iterations = value
		property_changed.emit({"iterations": value})
		_set_simulation_properties({Physics.Verlet.Property.ITERATIONS: value})
@export var radius: float = .1:
	set(value):
		if radius == value:
			return
		radius = value
		property_changed.emit({"radius": value})
		_set_simulation_properties({Physics.Verlet.Property.RADIUS: value})
@export var start_child: Node3D:
	set(value):
		start_child = value
@export var is_start_anchor: bool = true:
	set(value):
		if is_start_anchor == value:
			return
		is_start_anchor = value
		_set_simulation_properties({Physics.Verlet.Property.ANCHOR_START: value})
@export var start_point: Vector3:
	set(value):
		if start_point == value:
			return
		start_point = value
		_set_simulation_properties({Physics.Verlet.Property.FROM: value})
@export var stop_child: Node3D:
	set(value):
		stop_child = value
@export var is_stop_anchor: bool:
	set(value):
		if is_stop_anchor == value:
			return
		is_stop_anchor = value
		_set_simulation_properties({Physics.Verlet.Property.ANCHOR_STOP: value})
@export var stop_point: Vector3 = Vector3.DOWN:
	set(value):
		if stop_point == value:
			return
		stop_point = value
		_set_simulation_properties({Physics.Verlet.Property.TO: value})
@export_range(0, 1) var dampening: float = .1:
	set(value):
		if dampening == value:
			return
		dampening = value
		property_changed.emit({"dampening": value})
		_set_simulation_properties({Physics.Verlet.Property.DAMPENING: value})
@export_range(0, 100, 0.01, "or_greater") var mass: float = 1:
	set(value):
		if mass == value:
			return
		mass = value
		property_changed.emit({"mass": value})
		_set_simulation_properties({Physics.Verlet.Property.MASS: value})
@export var gravity_scale: float = 9.8:
	set(value):
		if gravity_scale == value:
			return
		gravity_scale = value
		property_changed.emit({"gravity_scale": value})
		_set_simulation_properties({Physics.Verlet.Property.GRAVITY_SCALE: value})
@export var wind_enabled: bool:
	set(value):
		if wind_enabled == value:
			return
		wind_enabled = value
		property_changed.emit({"wind_enabled": value})
		_set_simulation_properties({Physics.Verlet.Property.WIND_ENABLED: value})
@export_range(0, 100, 0.01, "or_greater") var wind_force: float:
	set(value):
		if wind_force == value:
			return
		wind_force = value
		property_changed.emit({"wind_force": value})
		_set_simulation_properties({Physics.Verlet.Property.WIND_FORCE: value})
@export var wind_direction: Vector3 = Vector3.RIGHT:
	set(value):
		if wind_direction == value:
			return
		wind_direction = value
		property_changed.emit({"wind_direction": value})
		_set_simulation_properties({Physics.Verlet.Property.WIND_DIRECTION: value})
@export_range(0, 1) var wind_turbulance_strength: float = 0.5:
	set(value):
		if wind_turbulance_strength == value:
			return
		wind_turbulance_strength = value
		property_changed.emit({"wind_turbulance_strength": value})
		_set_simulation_properties({Physics.Verlet.Property.WIND_TURBULANCE_STRENGTH: value})
@export_range(0, 1, 0.01, "or_greater") var wind_turbulance_smoothing: float = 1:
	set(value):
		if wind_turbulance_smoothing == value:
			return
		wind_turbulance_smoothing = value
		property_changed.emit({"wind_turbulance_smoothing": value})
		_set_simulation_properties({Physics.Verlet.Property.WIND_TURBULANCE_SMOOTHING: value})
		
@export_group("Collisions")
@export var collision_shape: Shape3D
@export_flags_3d_physics var collision_mask: int = 0:
	set(value):
		if collision_mask == value:
			return
		_set_simulation_properties({Physics.Verlet.Property.COLLISION_MASK: value})

@export_group("Rendering")
@export_range(3, 32) var sides: float = 6:
	set(value):
		sides = value
		_refresh()
@export var cap_ends: bool
@export var shade_type: MeshUtils.ShadeType = MeshUtils.ShadeType.FLAT:
	set(value):
		shade_type = value
		_refresh()
@export_range(12, 60) var frame_rate: float = 30
@export var material: Material:
	set(value):
		material = value
		_refresh()

@export_group("Debug")
@export var draw_debug: bool = true
@export var draw_color: Color = Color.MEDIUM_PURPLE
@export_tool_button("Play", "res://assets/icons/play_icon.svg") var play: Callable = _on_play
@export_tool_button("Pause", "res://assets/icons/pause_icon.svg") var pause: Callable = _on_pause
@export_tool_button("Reset", "res://assets/icons/reset_icon.svg") var reset: Callable = _on_reset
@export_tool_button("Bake", "res://assets/icons/bake_icon.svg") var bake: Callable = _on_bake

var simulation: Physics.Verlet.Simulation:
	get:
		return _simulation

@onready var _is_playing: bool = play_on_awake and not Engine.is_editor_hint()
var _frame_timer: float = 0
var _simulation: Physics.Verlet.Simulation
var _array_mesh: ArrayMesh
var _col_shapes: Array[CollisionShape3D]

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_VISIBILITY_CHANGED:
			if visible:
				set_process(true)
				_is_playing = play_on_awake and not Engine.is_editor_hint()
			else:
				set_process(false)
				_is_playing = false
		NOTIFICATION_TRANSFORM_CHANGED:
			_refresh()

func _ready() -> void:
	_reset()

func _physics_process(delta: float) -> void:
	if draw_debug:
		_draw_debug(delta)
	if not _is_playing:
		return 
	
	_simulation.update(delta)
	
	_frame_timer += delta
	var frame_time: float = 1.0 / frame_rate
	if _frame_timer >= frame_time:
		_frame_timer -= frame_time
		_refresh()
		frame_tick.emit()

#region buttons

func _on_play() -> void:
	_is_playing = true

func _on_pause() -> void:
	_is_playing = false

func _on_reset() -> void:
	_reset()

func _on_bake() -> void: 
	_is_playing = false
	
	var file_diag: FileDialog = FileDialog.new()
	var main_screen: Node = EditorInterface.get_editor_main_screen()
	main_screen.add_child(file_diag)
	
	file_diag.ok_button_text = "Bake"
	file_diag.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	file_diag.access = FileDialog.ACCESS_RESOURCES
	file_diag.filters = PackedStringArray(["*.tres"])
	file_diag.popup_centered()
	file_diag.file_selected.connect(func(path: String) -> void: _bake_to_path(path))
	
	await file_diag.tree_exited

func _bake_to_path(path: String) -> void:
	var file: String = path.split("//")[-1]
	var file_split: PackedStringArray = file.split('.')
	var file_name: String = file_split[0]
	var file_extension: String = file_split[-1]
	if file_name == "" or file_extension != "tres":
		
		var alert_popup: ConfirmationDialog = ConfirmationDialog.new()
		var main_screen: Node = EditorInterface.get_editor_main_screen()
		main_screen.add_child(alert_popup)
		
		alert_popup.title = "Alert"
		alert_popup.keep_title_visible = true
		alert_popup.dialog_text = "Unable to bake file - invalid file name or extension provided"
		alert_popup.remove_button(alert_popup.get_cancel_button())
		alert_popup.popup_centered()
		
		push_error("Unable to bake file - invalid file name or extension provided")
		return
	
	bake_started.emit()
	
	var node_name: String = "%s (Baked)" % name
	ResourceSaver.save(mesh, path, ResourceSaver.FLAG_COMPRESS)
	for node in get_parent().get_children():
		if node.name == node_name:
			print("Freeing node: %s" % node.name)
			node.queue_free()
			await node.tree_exited
	
	print('Baking new mesh...')
	var new_mesh: Resource = load(path) as ArrayMesh
	var new_mesh_instance: MeshInstance3D = MeshInstance3D.new()
	
	get_parent().add_child(new_mesh_instance)
	new_mesh_instance.owner = owner
	new_mesh_instance.global_position = global_position
	new_mesh_instance.global_rotation = global_rotation
	new_mesh_instance.name = node_name
	new_mesh_instance.mesh = new_mesh
	new_mesh_instance.material_override = material
	
	bake_finished.emit()
	print('Generated mesh saved to %s' % path)
	hide()
#endregion

func _set_simulation_properties(properties: Dictionary) -> void:
	if _simulation == null:
		return
	_simulation.set_properties(properties)
	_refresh()

func _init_simulation() -> void:
	var properties: Dictionary = {
		Physics.Verlet.Property.SEGMENTS: segments,
		Physics.Verlet.Property.ITERATIONS: iterations,
		Physics.Verlet.Property.RADIUS: radius,
		Physics.Verlet.Property.DAMPENING: dampening,
		Physics.Verlet.Property.MASS: mass,
		Physics.Verlet.Property.GRAVITY_SCALE: gravity_scale,
		Physics.Verlet.Property.WIND_ENABLED: wind_enabled,
		Physics.Verlet.Property.WIND_FORCE: wind_force,
		Physics.Verlet.Property.WIND_DIRECTION: wind_direction,
		Physics.Verlet.Property.WIND_TURBULANCE_STRENGTH: wind_turbulance_strength,
		Physics.Verlet.Property.WIND_TURBULANCE_SMOOTHING: wind_turbulance_smoothing,
		Physics.Verlet.Property.FROM: start_point,
		Physics.Verlet.Property.TO: stop_point,
		Physics.Verlet.Property.ANCHOR_START: is_start_anchor,
		Physics.Verlet.Property.ANCHOR_STOP: is_stop_anchor,
		Physics.Verlet.Property.COLLISION_MASK: collision_mask,
	}
	_simulation = Physics.Verlet.Simulation.new(properties)

func _enforce_collision() -> void:
	pass

func _draw_mesh() -> void:
	var points: Array[Physics.Verlet.Point] = _simulation.points
	
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var l: int = points.size() - 1
	for i in l:
		var cap_top: bool = cap_ends and i == 0
		var cap_bot: bool = cap_ends and i == l - 1 
		MeshUtils.Draw.draw_cylinder(st, sides, radius, points[i].position, points[i + 1].position, cap_top, cap_bot, shade_type)
	
	if _array_mesh == null:
		_array_mesh = ArrayMesh.new()
		mesh = _array_mesh
	_array_mesh.clear_surfaces()
	st.commit(_array_mesh)
	_array_mesh.surface_set_material(_array_mesh.get_surface_count() - 1, material)

func _sync_children() -> void:
	var points: Array[Physics.Verlet.Point] = _simulation.points
	if start_child != null:
		start_child.global_position = points[0].position + global_position
		start_child.look_at(points[1].position + global_position, start_child.basis.z)
		start_child.rotate_object_local(Vector3.RIGHT, -PI/2)
	if stop_child != null:
		stop_child.global_position = points[-1].position + global_position
		stop_child.look_at(points[-2].position + global_position, stop_child.basis.z)
		stop_child.rotate_object_local(Vector3.RIGHT, -PI/2)

func _reset() -> void:
	if _simulation == null:
		_init_simulation()
	else:
		_simulation.init()
	
	_refresh()

func _refresh() -> void:
	if _simulation == null:
		return
	
	_draw_mesh()
	_sync_children()

func _draw_debug(draw_time: float) -> void:
	if not Engine.is_editor_hint() or not visible:
		return
	
	var points: Array[Physics.Verlet.Point] = _simulation.points
	var positions: Array[Vector3] = []
	for point in points:
		positions.append(point.position + global_position)
	DebugDraw3D.draw_sphere(positions.pop_back(), radius, draw_color, draw_time)
	DebugDraw3D.draw_sphere(positions.pop_front(), radius, draw_color, draw_time)
	DebugDraw3D.draw_points(positions, DebugDraw3D.POINT_TYPE_SPHERE, radius / 2, draw_color, draw_time)
	if wind_force > 0 and wind_direction != Vector3.ZERO:
		var lines: PackedVector3Array = []
		for each in positions:
			var to: Vector3 = each 
			var from: Vector3 = each + wind_force * wind_direction
			DebugDraw3D.draw_arrow(from, to, draw_color, radius, false, draw_time)
