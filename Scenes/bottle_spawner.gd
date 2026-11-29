extends CSGBox3D

const BOTTLE = preload("uid://8foyldyj3lgb")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_3d_body_entered(body: Node3D) -> void:
	#var new_bottle = BOTTLE.instantiate()
	#self.add_child(new_bottle)
	#new_bottle.position = Vector3(0, 10, 0)
	pass
	


func _on_area_3d_area_entered(area: Area3D) -> void:
	var new_bottle = BOTTLE.instantiate()
	self.add_child(new_bottle)
	new_bottle.position = Vector3(0, 10, 0)
