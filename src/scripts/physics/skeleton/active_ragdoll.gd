class_name PhysicSkeleton3D
extends Skeleton3D
## A simple decorator for a [Skeleton3D] used present utility methods for starting, stopping, and 
## freezing the physics simulation.
##
## see also methods: [physics_bones_start_simulation], [physics_bones_stop_simulation]

## todo
@export var play_on_awake: bool = true
## todo
@export var is_active: bool:
	get:
		return is_active
	set(value):
		is_active = value
		if is_active:
			physical_bones_start_simulation()
		else:
			physical_bones_stop_simulation()
## todo
@export var is_frozen: bool:
	get:
		return is_frozen
	set(value):
		is_frozen = value
		if is_frozen: # todo
			pass
		else: # todo
			pass

## The [Skeleton3D] animation anim_target for which each bone of the ragdoll will attempt to 
## match. This is used to produce a reactive ragdoll atop animated skeletons.
@export var anim_target: Skeleton3D
##
@export_range(0, 1) var blend_ratio: float = 1.0
@export_group("Linear Spring")
## The spring coefficient used to control 
@export var linear_stiffness: float = 1200
## The spring dampening coefficient
@export var linear_dampen: float = 40
##
@export var max_force: float = 9999
@export_group("Angular Spring")
## The spring coefficient used to control 
@export var angular_stiffness: float = 4000
## The spring dampening coefficient
@export var angular_dampen: float = 80
##
@export var max_torque: float = 9999

var _bones: Array[PhysicalBone3D]
var _delta: float

func _enter_tree() -> void:
	child_entered_tree.connect(_on_child_entered)	
	child_exiting_tree.connect(_on_child_entered)

func _ready() -> void:
	if play_on_awake:
		is_active = true
	skeleton_updated.connect(_on_skeleton_updated)

func _on_child_entered(child: Node) -> void:
	if child is PhysicalBone3D:
		_bones.append(child)

func _on_child_exiting(child: Node) -> void:
	_bones.erase(child)

func _physics_process(delta: float) -> void:
	_delta = delta

func _on_skeleton_updated() -> void:
	if not is_active:
		return
	
	if anim_target == null:
		push_warning("no animation target")
		return
	
	#for bone in _bones:
		#bone.gravity_scale = 0
		#var idx := bone.get_bone_id()
		#var anim_pose: Transform3D = anim_target.global_transform * anim_target.get_bone_global_pose(idx)
		#var physics_pose: Transform3D = global_transform * get_bone_global_pose(idx) 
		#
		#var linear_diff: Vector3 = anim_pose.origin - physics_pose.origin
		#var angular_diff: Vector3 = (anim_pose.basis * physics_pose.basis.inverse()).get_euler()
		#
		#if linear_diff.length() > 1.0:
			#bone.global_position = anim_pose.origin
		#else: # apply spring force
			#var force: Vector3 = _spring(linear_stiffness, linear_diff, linear_dampen, bone.linear_velocity)
			#force = force.limit_length(max_force)
			#bone.linear_velocity += force * _delta
		#
		#
		## apply spring torque
		#var torque: Vector3 = _spring(angular_stiffness, angular_diff, angular_dampen, bone.angular_velocity)
		#torque = torque.limit_length(max_torque)
		#bone.angular_velocity += torque * _delta
	
		## apply blend ratio
		#var physics_basis: Basis = Basis(bone.angular_velocity.normalized(), bone.angular_velocity.length() * _delta) * bone.basis
		#var physics_pose: Transform3D = Transform3D(physics_basis, bone.transform.origin + bone.linear_velocity * _delta)
		#var physics_transform: Transform3D = global_transform * physics_pose
		#var pose: Transform3D = global_transform.affine_inverse() * physics_transform.interpolate_with(anim_pose, blend_ratio)
		#set_bone_global_pose_override(idx, pose, 1.0, true)
		

## Calculates the spring force using Hooke's Law and spring dampening.[br]
## [br]
## [i]F = (-k * x) - (c * v)[/i][br]
## [br]
## where,[br]
## [param k] The spring constant coefficient.[br]
## [param x] The damping factor.[br]
## [param c] Distance from equilibrium.[br]
## [param v] Relative velocity along the spring axis.[br]
## [br]
## @tutorial  [url]https://en.wikipedia.org/wiki/Hooke%27s_law[/url]
func _spring(k: float, x: Vector3, d: float, v: Vector3) -> Vector3:
	return (k * x) - (d * v)
