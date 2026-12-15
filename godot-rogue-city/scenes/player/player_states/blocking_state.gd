extends State

@export var player: Player
@export var animation_player: AnimationPlayer

func enter_state(_data: Dictionary = {}) -> void:
	player.can_attack = false
	player.can_move = false
	player.velocity = Vector3.ZERO
	animation_player.play("block")

func physics_update(_delta: float) -> void:
	var input_vector: Vector2 = Input.get_vector("player_move_left", "player_move_right", "player_move_forward", "player_move_back")
	var forward: Vector3 = -player.camera_arm.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	
	var right: Vector3 = player.camera_arm.global_transform.basis.x.normalized()
	
	var move_vector: Vector3 = right * input_vector.x - forward * input_vector.y
	player.velocity.x = move_vector.x * player.speed * 0.5
	player.velocity.z = move_vector.z * player.speed * 0.5

func handle_input(_event: InputEvent) -> void:
	if _event.is_action_released("block"):
		switch_state.emit("idle")
