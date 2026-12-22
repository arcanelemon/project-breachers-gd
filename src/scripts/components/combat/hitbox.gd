class_name Hitbox extends Area3D

# todo: on hit logic
# todo: cancel logic
# todo: reciept logic hit/blocked/parried
signal hit(receipt: DamageReceipt)

var _hit_cache: Array[int] = []

func clear() -> void:
	## Clears the current hit cache, allowing the hitbox to deal damage to any
	## number of target entities regardless whether it has been previously hit.
	pass

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)

func _on_area_entered(area: Area3D) -> void:
	_try_hit(area)

func _on_body_entered(body: Node3D) -> void:
	_try_hit(body)

func _try_hit(target: Node) -> void:
	pass

func _resolve_damage() -> void:
	pass
