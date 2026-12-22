class_name Damagable 
extends Node
## The "interface" used to define common methods for higher level damageables to
## implement.

## Applies the DamageContext and responds by returning a DamageReceipt 
## summarizing the event.
func apply_damage(context: DamageContext) -> DamageReceipt:
	push_error("not implemented")
	return null
