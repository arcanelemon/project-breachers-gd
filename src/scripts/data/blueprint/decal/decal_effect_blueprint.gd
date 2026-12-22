@tool
class_name DecalEffectBlueprint
extends Resource

# todo: consider saving lifetime/color settings into its own resource for reusability
@export var size: Vector2 = Vector2.ONE:
	set(v):
		size = v
		emit_changed()
@export var expires: bool = true:
	set(v):
		expires = v
		emit_changed()
@export var lifetime: float = 100:
	set(v):
		lifetime = v
		emit_changed()
@export var color_over_life: bool:
	set(v):
		color_over_life = v
		emit_changed()
@export var color_gradient: Gradient:
	set(v):
		color_gradient = v
		emit_changed()
@export var render_profile: RenderProfile:
	set(v):
		_disconnect_render_profile()
		render_profile = v
		_connect_render_profile()
		emit_changed()

func _connect_render_profile() -> void:
	if render_profile == null:
		return
	
	if !render_profile.changed.is_connected(_on_render_profile_changed):
		render_profile.changed.connect(_on_render_profile_changed)

func _disconnect_render_profile() -> void:
	if render_profile == null:
		return
	
	if render_profile.changed.is_connected(_on_render_profile_changed):
		render_profile.changed.disconnect(_on_render_profile_changed)

func _on_render_profile_changed() -> void:
	emit_changed()
