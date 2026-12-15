extends CharacterBody3D
class_name Player

@export var speed: float = 5.0
@export var rotation_speed: float = 10.0

@export var roll_duration: float = 0.6
@export var movement_state_machine: StateMachine
@export var attack_state_machine: StateMachine

@export var lock_on_area: Area3D

@onready var camera_arm: CameraArm = %Camera_Arm
@onready var mesh: Node3D = %Mesh
@onready var player_ui: CanvasLayer = %PlayerUI

var can_attack:bool = true
var can_move:bool = true

# can contain any body3D or area3D
var lock_on_target: CollisionObject3D

func _physics_process(delta: float) -> void:
	if !is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	
	if lock_on_target:
		camera_arm.look_at(lock_on_target.global_position)
		camera_arm.rotation_degrees.x -= 20.0 

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("toggle_lock_on"):
		if lock_on_target:
			lock_on_target.lock_on(false)
			lock_on_target = null
		else: try_lock_on()

func deactivate():
	movement_state_machine.change_state("nocontrol")
	camera_arm.process_mode = Node.PROCESS_MODE_DISABLED
	player_ui.hide()
	print("player deactivated")

func activate():
	movement_state_machine.change_state("moving")
	camera_arm.process_mode = Node.PROCESS_MODE_INHERIT
	player_ui.show()
	print("player activated")

func try_lock_on():
	# should first do a check with something like a ray from the player in camera direction
	# if the ray doesnt hit a legitimate target, try area
	
	var bodies = lock_on_area.get_overlapping_bodies()
	var valid_targets = []
	for body in bodies:
		if body.is_in_group("lock_on_target"):
			valid_targets.append(body)
	if valid_targets.is_empty(): return
	
	if valid_targets.size() == 1: lock_on(valid_targets[0])
	else:
		var shortest_dist:float = 999.0
		var closest_target:CollisionObject3D
		for target in valid_targets:
			var distance = (target.global_position - global_position).length_squared() # faster than length()
			if distance < shortest_dist:
				shortest_dist = distance
				closest_target = target
		lock_on(closest_target)

func lock_on(body: CollisionObject3D):
	if lock_on_target:
		lock_on_target.lock_on(false)
	lock_on_target = body
	body.lock_on(true)
