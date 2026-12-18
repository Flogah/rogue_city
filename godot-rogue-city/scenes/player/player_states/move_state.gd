extends State

@export var player: Player
@export var animation_player: AnimationPlayer

func enter_state(_data: Dictionary = {}) -> void:
	animation_player.play("RESET")
	player.can_attack = true

func update(delta: float) -> void:
	if !player:
		return
	if !player.can_move:
		return
	
	var input_vector: Vector2 = Input.get_vector("player_move_left", "player_move_right", "player_move_forward", "player_move_back")
	var forward: Vector3 = -player.camera_arm.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	
	var right: Vector3 = player.camera_arm.global_transform.basis.x.normalized()
	
	var move_vector: Vector3 = right * input_vector.x - forward * input_vector.y
	player.velocity.x = move_vector.x * player.speed
	player.velocity.z = move_vector.z * player.speed
	
	if move_vector.length_squared() > 0.001:
		var target_angle := atan2(-move_vector.x, -move_vector.z)
		player.mesh.global_rotation.y = lerp_angle(player.mesh.global_rotation.y, target_angle, player.rotation_speed * delta)
	elif player.lock_on_target:
		var pos: Vector3 = player.lock_on_target.global_position
		pos.y = player.global_position.y
		player.mesh.look_at(pos)
	
	if Input.is_action_just_pressed("roll") and player.is_on_floor():
		switch_state.emit("Rolling", { direction = move_vector })
		#print(input_vector)
