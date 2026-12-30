@tool
class_name DecalEffect
extends Node3D

@export var data: DecalData:
	set(value):
		if data == value:
			return
		_disconnect_data()
		data = value
		_connect_data()
		_refresh()
@export_tool_button("Reset", "res://assets/icons/editor/reset_icon.svg") var reset: Callable = _refresh


var _lifetime: float
var _decal: Node3D

func _init(data: DecalData = DecalData.new()) -> void:
	self.data = data

func _exit_tree() -> void:
	_disconnect_data()
	_cleanup()

func _ready() -> void:
	if data == null:
		return
	
	for child in get_children(true):
		if child.has_meta(Meta.GENERATED):
			_decal = child
			break
	
	_connect_data()
	_refresh()

func _process(delta: float) -> void:
	if data == null or Engine.is_editor_hint():
		return
	
	if data.expires:
		_lifetime += delta
		if _lifetime > data.lifetime:
			queue_free()
	
	if data.color_over_life:
		var t: float = _lifetime / max(data.lifetime, Math.Constants.EP)
		var color: Color = data.color_gradient.sample(t)
		data.render_profile.apply_tint(_decal, color)

func _refresh() -> void:
	_cleanup()
	_build()

func _build() -> void:
	if data == null or data.render_profile == null:
		return
	
	match data.render_profile.get_render_mode():
		RenderProfile.RenderMode.QUAD:
			_decal = data.render_profile.build(data.size)
		_:
			_decal = data.render_profile.build(data.size)
	
	_decal.set_meta(Meta.GENERATED, true)
	add_child(_decal, INTERNAL_MODE_FRONT)
	#if Engine.is_editor_hint():
		#var root: Node = get_tree().edited_scene_root
		#if root != null:
			#_decal.owner = root  # <- makes it show in the Scene dock
	

func _cleanup() -> void:
	if _decal == null:
		return
	
	if Engine.is_editor_hint():
		_decal.free()
	else:
		_decal.queue_free()
	_decal = null


func _connect_data() -> void:
	if data == null:
		return
	
	if !data.changed.is_connected(_on_data_changed):
		data.changed.connect(_on_data_changed)

func _disconnect_data() -> void:
	if data == null:
		return
	
	if data.changed.is_connected(_on_data_changed):
		data.changed.disconnect(_on_data_changed)

func _on_data_changed() -> void:
	_refresh()
