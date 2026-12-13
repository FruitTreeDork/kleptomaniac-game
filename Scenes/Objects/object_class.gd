extends RigidBody3D
class_name object


@export var obj_data: object_resource

var f : bool = false

func Throw(camera: Camera3D, speed : float):
	var direction = -camera.global_basis.z.normalized()
	self.linear_velocity = direction * speed

func Interact():
	pass

func _process(_delta: float) -> void:
	breaking()


func breaking():
	var colliding_bodies = self.get_colliding_bodies()
	await get_tree().physics_frame
	if colliding_bodies.size() > 0 and obj_data.thrown:
		if colliding_bodies[0].get_collision_layer_value(1):
			print(colliding_bodies[0])
			self.queue_free()
	
	
	
	
	if obj_data.durrability != -1:
		if obj_data.durrability != 1:
			obj_data.durrability -= 1
		else:
			obj_data.durrability = 0

### 
# for breaking: 
# if player throws and object collides, breaks upon impact
###
