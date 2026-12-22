class_name PlayerController extends Node

@export var motor: PlayerMotor
@export var interactor: PlayerInteractor

var _look_delta: Vector2 = Vector2.ZERO

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var yaw_delta = event.relative.x * -Settings.control_settings.mouse_sensitivity_x / 100
		var pitch_delta = event.relative.y * Settings.control_settings.mouse_sensitivity_y / 100
		if not Settings.control_settings.mouse_invert_pitch:
			pitch_delta *= -1
		_look_delta += Vector2(yaw_delta, pitch_delta)
	
	if event.is_action_pressed("player_crouch"):
		_on_crouch_down()
	elif event.is_action_released("player_crouch"):
		_on_crouch_up()
	
	if event.is_action_pressed("player_walk"):
		_on_walk_down()
	elif event.is_action_released("player_walk"):
		_on_walk_up()
	
	if event.is_action_pressed("player_interact"):
		_on_interact_down()
	elif event.is_action_released("player_interact"):
		_on_interact_up()

func _process(delta: float) -> void:
	var x = Input.get_axis("player_strafe_left", "player_strafe_right")
	var y = Input.get_axis("player_move_forward", "player_move_backward")
	_on_move_changed(Vector2(x, y))
	
	if _look_delta != Vector2.ZERO:
		_on_look_changed(_look_delta)
		_look_delta = Vector2.ZERO

func _on_look_changed(delta: Vector2) -> void:
	if motor != null:
		motor.try_look(delta)

func _on_move_changed(dir: Vector2) -> void:
	motor.try_move(dir)

func _on_crouch_down() -> void:
	if Settings.control_settings.crouch_mode == Types.InputMode.HOLD:
		motor.try_crouch(true)
	else:
		motor.try_crouch(!motor.wants_crouch)

func _on_crouch_up() -> void:
	if motor.wants_crouch:
		motor.try_crouch(false)

func _on_walk_down() -> void:
	if Settings.control_settings.walk_mode == Types.InputMode.HOLD:
		motor.try_walk(true)
	else:
		motor.try_walk(!motor.wants_walk)

func _on_walk_up() -> void:
	if motor.wants_walk:
		motor.try_walk(false)

func _on_interact_down() -> void:
	interactor.try_interact(motor)

func _on_interact_up() -> void:
	interactor.try_release()
