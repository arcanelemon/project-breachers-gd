class_name PlayerInteractor extends Node

signal focus_entered(context: InteractContext)
signal focus_exited

@export var probe: RayCast3D # todo: should this be a shapecast? how to display multiple nearby actions?

var _focus: Interactable

func try_interact(source: Node3D) -> void:
	if _focus == null:
		return
	
	_focus.set_trigger_enter(source)

func try_release() -> void:
	if _focus == null:
		return
	
	_focus.set_trigger_exit()

func _physics_process(delta: float) -> void:
	_check_focus()

# todo: this method thrashes when overlapping multiple objects
func _check_focus() -> void:
	var next: Interactable = null
	if probe.is_colliding():
		var target: Object = probe.get_collider()
		if target.has_meta(Meta.INTERACTABLE):
			var is_interactable: bool = target.get_meta(Meta.INTERACTABLE) as bool
			if is_interactable:
				var interactable: Interactable = target as Interactable
				if interactable != null:
					next = interactable
	
	if next == _focus:
		return
	
	if next == null:
		_on_focus_exit()
	else:
		_on_focus_enter(next)

func _on_focus_enter(focus: Interactable) -> void:
	print("Focus entered: %s" % focus.name)
	if _focus != null:
		_focus.cancel_trigger()
	
	_focus = focus
	focus_entered.emit()

func _on_focus_exit() -> void:
	print("Focus exited")
	if _focus != null:
		_focus.cancel_trigger()
	
	_focus = null
	focus_exited.emit()
