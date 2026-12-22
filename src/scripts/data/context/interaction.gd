class_name InteractAction extends Resource

@export_group("Tags")
@export var interaction_tag: Types.InteractionTag
@export var custom_tag: String

@export_subgroup("Exhaust")
@export var exhaust_enabled: bool
@export var is_exhausted: bool
