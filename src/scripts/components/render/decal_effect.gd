@tool
class_name DecalEffect
extends Node3D

@export var blueprint: DecalEffectBlueprint:
	set(value):
		if blueprint == value:
			return
		_disconnect_blueprint()
		blueprint = value
		_connect_blueprint()
		_refresh()
@export_tool_button("Reset", "res://assets/icons/editor/reset_icon.svg") var reset: Callable = _refresh


var _lifetime: float
var _decal: Node3D

func _init(blueprint: DecalEffectBlueprint = DecalEffectBlueprint.new()) -> void:
	self.blueprint = blueprint

func _exit_tree() -> void:
	_disconnect_blueprint()
	_cleanup()

func _ready() -> void:
	if blueprint == null:
		return
	
	for child in get_children(true):
		if child.has_meta(Meta.GENERATED):
			_decal = child
			break
	
	_connect_blueprint()
	_refresh()

func _process(delta: float) -> void:
	if blueprint == null or Engine.is_editor_hint():
		return
	
	if blueprint.expires:
		_lifetime += delta
		if _lifetime > blueprint.lifetime:
			queue_free()
	
	if blueprint.color_over_life:
		var t: float = _lifetime / max(blueprint.lifetime, Math.Constants.EP)
		var color: Color = blueprint.color_gradient.sample(t)
		blueprint.render_profile.apply_tint(_decal, color)

func _refresh() -> void:
	_cleanup()
	_build()

func _build() -> void:
	if blueprint == null or blueprint.render_profile == null:
		return
	
	match blueprint.render_profile.get_render_mode():
		RenderProfile.RenderMode.QUAD:
			_decal = blueprint.render_profile.build(blueprint.size)
		_:
			_decal = blueprint.render_profile.build(blueprint.size)
	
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


func _connect_blueprint() -> void:
	if blueprint == null:
		return
	
	if !blueprint.changed.is_connected(_on_blueprint_changed):
		blueprint.changed.connect(_on_blueprint_changed)

func _disconnect_blueprint() -> void:
	if blueprint == null:
		return
	
	if blueprint.changed.is_connected(_on_blueprint_changed):
		blueprint.changed.disconnect(_on_blueprint_changed)

func _on_blueprint_changed() -> void:
	_refresh()
