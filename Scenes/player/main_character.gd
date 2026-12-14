extends CharacterBody3D

class_name player


const ACCELERATION : float = 80.0
const DECELERATION : float = 20.0
const WALKING_SPEED : float = 5.0
const SPRINTING_SPEED : float = 8.0
const CROUCHING_SPEED : float = 3.0
const JUMP_VELOCITY : float = 4.5

const WALKING_FOV = 90.0
const SPRINTING_FOV = 100.0
const SENSITIVITY : float = 0.003

const PUSH_FORCE : float = 2.0
const MIN_THROW_VELOCITY = 1.5
const MAX_THROW_VELOCITY = 15.0

const HAND_SNAP_DISTANCE : float = 1.5
const BODY_SNAP_DISTANCE : float = 1.0

const ARM_BACK : float = 200
const WALKING_DEPTH : float = 0.0
const CROUCHING_DEPTH : float = -0.8

var curr_speed : float = 5.0
var curr_fov = 90.0
var sprinting : bool = false
var crouching : bool = false
var toggle_sprint : bool = false
var toggle_crouch : bool = false

var in_settings : bool = false

var tilt_amount: float = 1.0
var tilt_speed: float = 10.0

var left_state : Dictionary = {
	"throw_start": false,
	"throwing": false,
	"interacting": false
}
var right_state : Dictionary = {
	"throw_start": false,
	"throwing": false,
	"interacting": false
}

var left_hand_item : object
var right_hand_item : object

@onready var physics_body : RigidBody3D = $PhysicsBody
@onready var walking_physics_body_coll : CollisionShape3D = $PhysicsBody/WalkingCollisionShape3D
@onready var crouching_physics_body_coll : CollisionShape3D = $PhysicsBody/CrouchingCollisionShape3D

@onready var walking_mesh : MeshInstance3D = $WalkingMeshInstance3D
@onready var crouching_mesh : MeshInstance3D = $CrouchingMeshInstance3D

@onready var walking_body_coll : CollisionShape3D = $WalkingCollisionShape3D
@onready var crouching_body_coll : CollisionShape3D = $CrouchingCollisionShape3D

@onready var crouch_detection : ShapeCast3D = $CrouchDetectionShapeCast3D

@onready var head : Node3D = $Head
@onready var camera : Camera3D = $Head/Camera3D

@onready var left_hand : RigidBody3D = $Hands/LeftHand
@onready var right_hand : RigidBody3D = $Hands/RightHand

@onready var left_hand_marker : Marker3D = $Head/Camera3D/MarkerLeftHand
@onready var right_hand_marker : Marker3D = $Head/Camera3D/MarkerRightHand

@onready var left_hand_area : Area3D = $Hands/LeftHand/LeftHandArea
@onready var right_hand_area : Area3D = $Hands/RightHand/RightHandArea

@onready var left_hand_coll : CollisionShape3D = $Hands/LeftHand/CollisionShape3D
@onready var right_hand_coll : CollisionShape3D = $Hands/RightHand/CollisionShape3D

@onready var right_hand_obj : Node3D = $Hands/RightHand/right_hand_obj
@onready var left_hand_obj : Node3D = $Hands/LeftHand/left_hand_obj
@onready var two_handed_obj_pos : Node3D = $Hands/RightHand/two_handed_obj_pos

@onready var left_hand_throw_timer : Timer = $Hands/LeftHandThrowTimer
@onready var right_hand_throw_timer : Timer = $Hands/RightHandThrowTimer

@onready var left_hand_charge : ProgressBar = $left_hand_charge
@onready var right_hand_charge : ProgressBar = $right_hand_charge

@export var ingame_ui: Control
@export var enemy : CharacterBody3D


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	ingame_ui.settings_toggled.connect(_on_settings_toggled)
	physics_body.add_collision_exception_with(self)
	for hand in [left_hand, right_hand]:
		hand.add_collision_exception_with(self)
		hand.add_collision_exception_with(physics_body)


func _unhandled_input(event: InputEvent) -> void:
	HandleMouseLook(event)


# Checks settings signal from the InGameUI scene if mouse cursor is activated
func _on_settings_toggled(is_toggled: bool):
	in_settings = is_toggled
	for i in left_state:
		left_state[i] = false
	for i in right_state:
		right_state[i] = false
	left_hand_throw_timer.stop()
	right_hand_throw_timer.stop()
	left_hand_charge.value = 0.0
	right_hand_charge.value = 0.0


func _physics_process(delta: float) -> void:
	# Adds the gravity for player, regardless if they are paused or not
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# If mouse cursor isn't activated, player input is allowed
	if !in_settings:
		HandleInput(delta)
	else:
		HandlePlayerMovement(Vector3.ZERO, delta)
	
	move_and_slide()
	
	HandleBodyFollow(delta)
	HandleHandFollow(left_hand, left_hand_marker, delta)
	HandleHandFollow(right_hand, right_hand_marker, delta)


func _on_right_hand_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("objects") and body is object and !right_hand_item:
		var held_object : object = body
		if !held_object.obj_data.two_handed:
			held_object.process_mode = Node.PROCESS_MODE_DISABLED
			held_object.reparent(right_hand_obj)
			held_object.position = held_object.obj_data.hand_offset
			held_object.rotation = Vector3.ZERO
			held_object.obj_data.in_hand = true
			right_hand_item = held_object
		elif !left_hand_item:
			held_object.reparent(two_handed_obj_pos)
			held_object.position = held_object.obj_data.hand_offset
			held_object.rotation = Vector3.ZERO
			held_object.process_mode = Node.PROCESS_MODE_DISABLED
			held_object.obj_data.in_hand = true
			right_hand_item = held_object
			left_hand_item = held_object
			right_hand.visible = true
			left_hand.visible = true


func _on_left_hand_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("objects") and body is object and !left_hand_item:
		var held_object : object = body
		if !held_object.obj_data.two_handed:
			held_object.process_mode = Node.PROCESS_MODE_DISABLED
			held_object.reparent(left_hand_obj)
			held_object.position = Vector3(-held_object.obj_data.hand_offset.x, held_object.obj_data.hand_offset.y, held_object.obj_data.hand_offset.z)
			held_object.rotation = Vector3.ZERO
			held_object.obj_data.in_hand = true
			left_hand_item = held_object
		elif !right_hand_item:
			held_object.reparent(two_handed_obj_pos)
			held_object.position = held_object.obj_data.hand_offset
			held_object.rotation = Vector3.ZERO
			held_object.process_mode = Node.PROCESS_MODE_DISABLED
			held_object.obj_data.in_hand = true
			right_hand_item = held_object
			left_hand_item = held_object
			right_hand.visible = true
			left_hand.visible = true


func HandleBodyFollow(delta: float) -> void:
	var offset = global_position - physics_body.global_position
	
	# Teleports the body back if it gets caught by a wall or object
	if offset.length() > BODY_SNAP_DISTANCE:
		physics_body.global_position = global_position
		physics_body.linear_velocity = Vector3.ZERO
		return
	
	physics_body.linear_velocity = velocity + (offset / delta)


# Handles the hand nodes following the camera
func HandleHandFollow(hand: RigidBody3D, marker: Marker3D, delta: float):
	var offset = marker.global_position - hand.global_position
	
	# Teleports the hands back if it gets caught by a wall or object
	if offset.length() > HAND_SNAP_DISTANCE:
		hand.global_transform = marker.global_transform
		hand.linear_velocity = Vector3.ZERO
		hand.angular_velocity = Vector3.ZERO
		return
	
	hand.linear_velocity = offset / delta + velocity
	
	var rot = (marker.global_basis * hand.global_basis.inverse()).get_rotation_quaternion()
	if rot.w < 0.0:
		rot = -rot
	hand.angular_velocity = rot.get_axis() * (rot.get_angle() / delta)


# Handles all player input 
func HandleInput(delta: float):
	HandleWASDInput(delta)
	HandleJump()
	HandleThrow(left_hand_item, left_hand_obj, left_hand_throw_timer, left_state, "left_click")
	HandleThrow(right_hand_item, right_hand_obj, right_hand_throw_timer, right_state, "right_click")
	HandleItemDrop(left_hand_obj, left_hand_item, "drop_item_left")
	HandleItemDrop(right_hand_obj, right_hand_item, "drop_item_right")
	HandleHandExtend(left_hand, left_hand_area, left_hand_coll, left_hand_item, "left_click")
	HandleHandExtend(right_hand, right_hand_area, right_hand_coll, right_hand_item, "right_click")
	
	left_hand_charge.value = left_hand_throw_timer.wait_time - left_hand_throw_timer.time_left
	right_hand_charge.value = right_hand_throw_timer.wait_time - right_hand_throw_timer.time_left


# Obtains the WASD Input Direction and Velocity for Player
func HandleWASDInput(delta: float):
	var input_dir = Input.get_vector("left", "right", "up", "down")
	var direction = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var camera_tilt = deg_to_rad(-input_dir.x * tilt_amount)
	camera.rotation.z = lerp_angle(camera.rotation.z, camera_tilt, tilt_speed * delta)
	camera.fov = lerp(camera.fov, curr_fov, 6 * delta)
	HandlePlayerMovement(direction, delta)


func HandlePlayerMovement(direction: Vector3, delta: float):
	if toggle_crouch:
		if Input.is_action_pressed("crouch"):
			crouching = !crouching
	else:
		if Input.is_action_just_pressed("crouch"):
			crouching = true
		elif Input.is_action_just_released("crouch"):
			crouching = false
	
	if toggle_sprint:
		if Input.is_action_just_pressed("sprint"):
			sprinting = !sprinting
	else:
		if Input.is_action_just_pressed("sprint"):
			sprinting = true
		elif Input.is_action_just_released("sprint"):
			sprinting = false
	
	if crouching:
		curr_speed = CROUCHING_SPEED
		curr_fov = WALKING_FOV
		head.position.y = lerp(head.position.y, CROUCHING_DEPTH, 10 * delta)
		walking_body_coll.disabled = true
		walking_physics_body_coll.disabled = true
		crouching_body_coll.disabled = false
		crouching_physics_body_coll.disabled = false
		walking_mesh.visible = false
		crouching_mesh.visible = true
	elif sprinting:
		curr_speed = SPRINTING_SPEED
		curr_fov = SPRINTING_FOV
		head.position.y = lerp(head.position.y, WALKING_DEPTH, 10 * delta)
		walking_body_coll.disabled = false
		walking_physics_body_coll.disabled = false
		crouching_body_coll.disabled = true
		crouching_physics_body_coll.disabled = true
		walking_mesh.visible = true
		crouching_mesh.visible = false
	elif !crouch_detection.is_colliding():
		curr_speed = WALKING_SPEED
		curr_fov = WALKING_FOV
		head.position.y = lerp(head.position.y, WALKING_DEPTH, 10 * delta)
		walking_body_coll.disabled = false
		walking_physics_body_coll.disabled = false
		crouching_body_coll.disabled = true
		crouching_physics_body_coll.disabled = true
		walking_mesh.visible = true
		crouching_mesh.visible = false
	
	var velocity_rate : float = 0.0
	if direction:
		velocity_rate = ACCELERATION
	else:
		velocity_rate = DECELERATION
	
	var current_velocity : Vector2 = Vector2(velocity.x, velocity.z)
	var goal_velocity : Vector2 = Vector2(direction.x, direction.z) * curr_speed
	current_velocity = current_velocity.move_toward(goal_velocity, velocity_rate * delta)
	
	velocity.x = current_velocity.x
	velocity.z = current_velocity.y


# Capturing Mouse Look for Player
func HandleMouseLook(event: InputEvent):
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		head.rotate_y(-event.relative.x * SENSITIVITY)
		camera.rotate_x(-event.relative.y * SENSITIVITY)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-60), deg_to_rad(60))


# Handles Jumping for Player
func HandleJump():
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY


# Handles Extending Hand When Player is Holding Click or if Item is in Hand
func HandleHandExtend(hand: Node3D, hand_area: Area3D, hand_coll: CollisionShape3D, hand_item: object, input: String):
	var extended = Input.is_action_pressed(input) or hand_item != null

	hand.visible = extended
	hand_area.process_mode = Node.PROCESS_MODE_INHERIT if extended else Node.PROCESS_MODE_DISABLED

	if hand_coll.disabled == extended:
		hand_coll.set_deferred("disabled", not extended)


# Handles Dropping the Item by Reparenting From the Hand to the World
func HandleItemDrop(hand_obj: Node3D, hand_item: object, input: String):
	if Input.is_action_just_pressed(input):
		RemoveItem(hand_obj, hand_item)


# Handles removing the item from the players hand and giving it back physics
func RemoveItem(hand_obj : Node3D, hand_item : object):
	if hand_item:
		if !hand_item.obj_data.two_handed:
			hand_obj.get_child(0).process_mode = Node.PROCESS_MODE_INHERIT
			hand_obj.get_child(0).obj_data.in_hand = false
			hand_obj.get_child(0).reparent(self.get_parent())
			if hand_obj == left_hand_obj:
				left_hand_item = null
			else:
				right_hand_item = null
		elif hand_item and hand_item.obj_data.two_handed:
			two_handed_obj_pos.get_child(0).process_mode = Node.PROCESS_MODE_INHERIT
			two_handed_obj_pos.get_child(0).obj_data.in_hand = false
			two_handed_obj_pos.get_child(0).reparent(self.get_parent())
			right_hand_item = null
			left_hand_item = null


# Handles throwing the item in the players hand
func HandleThrow(hand_item, hand_obj, hand_throw_timer : Timer, state : Dictionary, input : String):
	if Input.is_action_just_pressed(input) and hand_item:
		state.throw_start = true
		hand_throw_timer.start()
		state.throwing = false
		state.interacting = true
	
	if state.throw_start and Input.is_action_pressed(input) and hand_item:
		if hand_throw_timer.time_left <= 0.4:
			state.throwing = true
			state.interacting = false
	
	if Input.is_action_just_released(input):
		if state.throw_start and hand_item:
			if state.throwing:
				var throw_velocity = (hand_throw_timer.wait_time - hand_throw_timer.time_left) * 30
				hand_item.Throw(camera, throw_velocity)
				hand_item.obj_data.thrown = true
				RemoveItem(hand_obj, hand_item)
			elif state.interacting:
				hand_item.Interact()
		
		state.throw_start = false
		state.throwing = false
		state.interacting = false
		hand_throw_timer.stop()
