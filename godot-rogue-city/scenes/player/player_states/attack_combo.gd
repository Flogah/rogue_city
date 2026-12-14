extends State

@export var animation_player: AnimationPlayer
@export var animation_name: String
@export var next_combo_step: State
@export var next_combo_input: String
var combo:bool = false
var direction: Vector3
var player: Player
var timer:float = 0.0

func enter_state(_data: Dictionary = {}) -> void:
	if _data.player_node is Player:
		player = _data.player_node
	if player:
		player.can_move = false
		var input_vector: Vector2 = Input.get_vector("player_move_left", "player_move_right", "player_move_forward", "player_move_back")
		var forward: Vector3 = -player.camera_arm.global_transform.basis.z
		forward.y = 0.0
		forward = forward.normalized()
		var right: Vector3 = player.camera_arm.global_transform.basis.x.normalized()
		direction = right * input_vector.x - forward * input_vector.y
		if direction.length_squared() < 0.001:
			direction = -player.global_transform.basis.z.normalized()
			var target_angle := atan2(-direction.x, -direction.z)
			player.mesh.rotation.y = target_angle
		# doesnt find the mesh rotation property
		# needs a fix
		#var tween: Tween = create_tween()
		#tween.tween_property(player, "mesh.rotation.y", target_angle, 0.05)
	
	animation_player.play(animation_name)
	animation_player.animation_finished.connect(end_combo)

func update(_delta: float) -> void:
	if !direction:
		return
	if !player:
		return
	
	if timer < 0.3:
		player.velocity = direction * player.speed * 1.
	else:
		player.velocity = Vector3.ZERO
	timer += _delta

func handle_input(_event: InputEvent) -> void:
	if next_combo_input == null:
		return
	if next_combo_step == null:
		return
	if _event.is_action_pressed(next_combo_input) and !combo:
		combo = true
		animation_player.animation_finished.disconnect(end_combo)
		animation_player.animation_finished.connect(continue_combo)

func exit_state() -> void:
	combo = false
	player = null
	timer = 0.0

func end_combo(_str):
	animation_player.animation_finished.disconnect(end_combo)
	switch_state.emit("idle")

func continue_combo(_str):
	animation_player.animation_finished.disconnect(continue_combo)
	switch_state.emit(next_combo_step.get_id(), { direction = direction, player_node = player})
