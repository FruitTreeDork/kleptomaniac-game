extends RigidBody3D

var stiffness : float = 10.0
var damping : float = 4.0
var original_direction : Vector3


func _ready():
	original_direction = global_basis.z


func _physics_process(_delta):
	var angle = original_direction.signed_angle_to(global_basis.z, Vector3.UP)
	var torque = -angle * stiffness - angular_velocity.y * damping
	apply_torque(global_basis.y * torque)
