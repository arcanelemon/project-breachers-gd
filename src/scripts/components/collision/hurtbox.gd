class_name Hurtbox extends Damagable

signal damage_received(body_part: Types.BodyPart, context: DamageContext)

@export var entity_root: Entity
@export var body_part: Types.BodyPart

func apply_damage(context: DamageContext) -> DamageReceipt:
	
	damage_received.emit(body_part, context)
	_spawn_vfx()
	
	var receipt: DamageReceipt = DamageReceipt.new()
	receipt.damage_id = entity_root.get_entity_id()
	receipt.affiliation = entity_root.affiliation
	receipt.surface = Types.Surface.Type.BODY
	receipt.result = Types.DamageResult.CONFIRMED
	return receipt

# todo
func _spawn_vfx() -> void:
	pass
