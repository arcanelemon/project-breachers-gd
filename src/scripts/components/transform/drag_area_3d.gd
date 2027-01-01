class_name DragArea3D
extends Area3D

@export var drag_plane: DragPlane3D # TODO: revisit me! Consider decoupling this.
@export var deadzone: float
@export var snap: bool = true
@export var inertia_enabled: bool 
@export var inertia_dampening: float = 5.0 

var _has_mouse: bool
var _is_dragging: bool
var _drag_offset: Vector3
var _drag_velocity: Vector2
var _drag_position: Vector2
var _active_plane: Plane


func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _process(delta: float) -> void:
	if inertia_enabled and not _is_dragging:
		_apply_inertia(delta)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if _has_mouse and event.pressed:
				_begin_drag()
			elif not event.pressed:
				_is_dragging = false
	elif event is InputEventMouse:
		if event.relative.length() <= deadzone:
			return
		if _is_dragging:
			_do_drag(event.position)

func _on_mouse_entered() -> void:
	_has_mouse = true

func _on_mouse_exited() -> void:
	_has_mouse = false

func _begin_drag() -> void:
	var mouse_position: Vector2 = get_viewport().get_mouse_position()
	_active_plane = drag_plane.global_plane
	
	if not snap:
		var from: Vector3 = get_viewport().get_camera_3d().project_ray_origin(mouse_position)
		var to :Vector3 = get_viewport().get_camera_3d().project_position(mouse_position, 1000)
		var space: PhysicsDirectSpaceState3D  = get_world_3d().direct_space_state
		
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to)
		query.collide_with_areas = true
		query.collide_with_bodies = false
		query.collision_mask = collision_layer
		
		var hit: Dictionary = space.intersect_ray(query)
		if not hit or hit.collider != self:
			return
		_active_plane.d = _active_plane.normal.dot(hit.position)
		_drag_offset = global_position - hit.position

	_drag_position = mouse_position
	_drag_velocity = Vector2.ZERO
	_is_dragging = true
	_to_plane(mouse_position)

func _do_drag(mouse_position: Vector2) -> void:
	_to_plane(mouse_position)
	_drag_velocity = mouse_position - _drag_position
	_drag_position = mouse_position

func _apply_inertia(delta: float) -> void:
	_drag_velocity = _drag_velocity.lerp(Vector2.ZERO, inertia_dampening * delta)
	_drag_position += _drag_velocity
	_to_plane(_drag_position)

func _intersect_plane(mouse_position: Vector2) -> Variant:
	var camera: Camera3D = get_viewport().get_camera_3d()
	var from: Vector3 = camera.project_ray_origin(mouse_position)
	var dir: Vector3 = camera.project_ray_normal(mouse_position)
	return _active_plane.intersects_ray(from, dir)

func _to_plane(mouse_position: Vector2) -> void:
	var intersect: Variant = _intersect_plane(mouse_position)
	if intersect == null:
		return
	global_position = intersect if snap else intersect + _drag_offset
