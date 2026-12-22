class_name Interactable extends Node

signal triggered(source: Node3D, interaction: InteractAction)

@export var make_unique: bool = true
@export var context: InteractContext

var _is_active: bool
var _source: Node3D

func set_trigger_enter(source: Node3D) -> void:
	if context == null:
		_push_context_warning()
		return
	
	_is_active = true
	_source = source

func set_trigger_exit() -> void:
	if not _is_active:
		return
	
	if _is_action_valid(context.tap_action):
		_fire(context.tap_action)
	
	cancel_trigger()

func cancel_trigger() -> void:
	if not _is_active:
		return
	
	_is_active = false
	_source = null

func _ready() -> void:
	set_meta(Meta.INTERACTABLE, true)
	_make_unique()

func _process(delta: float) -> void:
	if context == null:
		return
	
	if context.hold_action != null:
		if _is_active:
			_update_hold_action(delta)
		_decay_hold_action(delta)

func _make_unique() -> void:
	if not make_unique:
		return
	context = context.duplicate(true)

func _is_action_valid(action: InteractAction) -> bool:
	return action != null and !action.is_exhausted

func _update_hold_action(delta: float) -> void:
	var action: InteractAction = context.hold_action
	if !_is_action_valid(action):
		return
	
	action.hold_progress += delta / action.hold_time
	if action.progress >= 1.0:
		action.progress = 0
		_fire(action)

func _decay_hold_action(delta: float) -> void:
	var action: InteractAction = context.hold_action
	if !_is_action_valid(action):
		return
	
	if action.mode != Types.TriggerMode.HOLD:
		return
	
	if !action.decay:
		return
	
	action.progress -= action.decay_rate * (delta / action.hold_time)
	action.progress = max(action.progress, 0)

func _fire(action: InteractAction) -> void:
	_is_active = false
	if action.exhaust_enabled:
		action.is_exhausted = true
	triggered.emit(_source, action)
	print("Fired trigger on %s for interact action: %s" % [context.name, action.to_string()])

func _push_context_warning() -> void:
	push_warning("Interactable has no context.")
