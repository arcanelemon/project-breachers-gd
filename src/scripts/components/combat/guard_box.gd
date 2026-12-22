
# todo: replicate hurtbox functionality but return receipt for blocking
class_name GuardBox extends Damagable

signal damage_intercepted(context: DamageContext, receipt: DamageReceipt)

## The entity root node used to construct the damageable's ID.
@export var entity_root: Entity

## The runtime enum indicating the mode in which this box operating and how it should respond when
## constructing a damage receipt. 
@export var mode: Types.GuardMode

func apply_damage(context: DamageContext) -> DamageReceipt:
	## The implementation of Damagable.apply_damage.
	
	var receipt: DamageReceipt = DamageReceipt.new()
	receipt.damage_id = entity_root.get_entity_id()
	receipt.affiliation = entity_root.affiliation
	
	match mode:
		Types.GuardMode.BLOCK:
			receipt.result = Types.DamageResult.BLOCKED
		Types.GuardMode.PARRY:
			receipt.result = Types.DamageResult.PARRIED
	
	return receipt
