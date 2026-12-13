extends CharacterBody3D
class_name Player

@export var speed: float = 5.0
@export var rotation_speed: float = 10.0

@export var roll_duration: float = 0.6
@export var movement_state_machine: StateMachine
@export var attack_state_machine: StateMachine

@onready var camera_arm: CameraArm = %Camera_Arm
@onready var mesh: Node3D = %Mesh
@onready var player_ui: CanvasLayer = %PlayerUI

var can_attack:bool = true

func _physics_process(delta: float) -> void:
	if !is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack_horizontal") and can_attack:
		print("I am attacking!")
		velocity = Vector3.ZERO
		attack_state_machine.change_state("attack_h1", { direction = velocity.normalized(), player_node = self })
		can_attack = false
	if event.is_action_pressed("attack_vertical") and can_attack:
		velocity = Vector3.ZERO
		attack_state_machine.change_state("attack_v1", { direction = velocity.normalized(), player_node = self })
		can_attack = false

func deactivate():
	movement_state_machine.change_state("nocontrol")
	camera_arm.process_mode = Node.PROCESS_MODE_DISABLED
	player_ui.hide()
	can_attack = false
	print("player deactivated")

func activate():
	movement_state_machine.change_state("moving")
	camera_arm.process_mode = Node.PROCESS_MODE_INHERIT
	player_ui.show()
	print("player activated")
	
	
