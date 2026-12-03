extends CharacterBody3D

@onready var animation_player: AnimationPlayer = $person_animated_loop/AnimationPlayer
@onready var ray_cast_3d: RayCast3D = $RayCast3D

@onready var physical_bone_simulator_3d: PhysicalBoneSimulator3D = $person_animated_loop/Armature/Skeleton3D/PhysicalBoneSimulator3D
@onready var default_col: CollisionShape3D = $default_col

const SPEED = 100

var health = 100

var target_body

signal player_detected(is_detected: bool)

enum {  idle = 0,
		walking = 1,
		too_close = 2,
		dead = 3,
	}


var state : int = idle

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	state = idle
	animation_player.play("wave")
	physical_bone_simulator_3d.process_mode = Node.PROCESS_MODE_DISABLED


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if state == idle:
		velocity = Vector3.ZERO
		self.rotate_y(1* delta)
		animation_player.play("wave")
		#move_and_slide()
		if ray_cast_3d.is_colliding() and ray_cast_3d.get_collider().name == "drizzle":
			target_body = ray_cast_3d.get_collider()
			state = walking
		player_detected.emit(false)
	elif (state == walking) or (ray_cast_3d.is_colliding() and ray_cast_3d.get_collider().name == "drizzle"):
		if target_body:
			self.look_at(target_body.position)
			self.rotation.x = 0
			self.rotation.z = 0
			var dir = global_position.direction_to(target_body.global_position)
			velocity = dir * SPEED * delta
			#move_and_slide()
			animation_player.play("shmoving")
			player_detected.emit(false)
	elif state == too_close:
		velocity = Vector3.ZERO
		self.look_at(target_body.position)
		self.rotation.x = 0
		self.rotation.z = 0
		animation_player.play("wave")
		player_detected.emit(true)
	elif state == dead:
		velocity = Vector3.ZERO
		default_col.disabled = true
		animation_player.stop()
		physical_bone_simulator_3d.process_mode = Node.PROCESS_MODE_INHERIT
		ragdoll()
	
	if self.get_slide_collision_count() > 0:
		for i in self.get_slide_collision_count():
			if self.get_slide_collision(i).get_collider().is_in_group("objects"):
				state = dead
	
	#if self.get_slide_collision_count() > 0:
		#for i in self.get_slide_collision_count():
			#print(self.get_slide_collision(i).get_collider())
			#pass
	move_and_slide()


func _on_detection_area_body_entered(body: Node3D) -> void:
	if body.name == "drizzle" and state != too_close and state != dead:
		print("H")
		target_body = body
		state = walking


func _on_detection_area_body_exited(body: Node3D) -> void:
	if body.name == "drizzle" and state != dead:
		state = idle


func _on_too_close_body_entered(body: Node3D) -> void:
	if body.name == "drizzle" and state != dead:
		target_body = body
		state = too_close


func _on_too_close_body_exited(body: Node3D) -> void:
	if body.name == "drizzle" and state != dead:
		target_body = body
		state = walking

func ragdoll() -> void:
	physical_bone_simulator_3d.physical_bones_start_simulation()
	pass

func detect_collision() -> void:
	if get_slide_collision_count() > 0:
		for i in get_slide_collision_count():
			print(get_slide_collision(i).get_collider())
