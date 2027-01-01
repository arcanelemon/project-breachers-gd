class_name DamageReceipt
extends Resource

## The ID assocaited with the damageable entity. For most practical cases this
## should be equivalent to the instance ID of the root node associated with an 
## entity.
@export var damage_id: int

@export var affiliation: Types.Affiliation = Types.Affiliation.NONE
@export var surface: Types.Surface.Type
@export var result: Types.DamageResult
