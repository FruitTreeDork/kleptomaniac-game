extends AnimationPlayer

var parent = self

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.play(get_animation_list()[0])
	while parent != null and parent is not RigidBody3D:
		parent = parent.get_parent()
	#print(parent)
	
