@tool
class_name QuadRenderProfile
extends RenderProfile

@export var material: Material:
	set(v):
		material = v
		emit_changed()

func get_render_mode() -> RenderMode:
	return RenderMode.QUAD

func apply_tint(node: Node3D, color: Color) -> void:
	var mesh_instance: MeshInstance3D = node as MeshInstance3D
	if mesh_instance == null:
		push_error("expected type QuadRenderProfile; got: %s" % get_class())
		return

	if mesh_instance.mesh == null:
		return
	
	var mat: Material = mesh_instance.mesh.material # todo: godot has to infer this, perhaps thers a better solution
	if mat is StandardMaterial3D:
		(mat as StandardMaterial3D).albedo_color = color

func build(size: Vector2) -> MeshInstance3D:
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	
	if material != null:
		var mat: Material = material#.duplicate() # todo: how to handle this? if we don't duplicate, then we risk altering the stake of all material instances, however if we do then we can not change it via the inspector
		mesh_instance.mesh.material = mat
	return mesh_instance
