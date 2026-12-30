extends Node



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#print(get_script().get_script_method_list())
	pass

func find_interact(obj_name : String) -> void:
	var found_interact : bool = false
	for i in  get_script().get_script_method_list():
		#print(i.name)
		if i.name.contains(obj_name):
			call(i.name)
			found_interact = true
	if !found_interact:
		print("Object has no interaction")
	

## Note: in order for the above function to work, the global interact functions must not be void!

func bottle_interact():
	print("You are now intoxicated")
