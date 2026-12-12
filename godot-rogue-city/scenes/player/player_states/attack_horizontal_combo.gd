extends State

@export var animation_player: AnimationPlayer
var combo:bool = false
var direction
var player
var timer:float = 0.0

func enter_state(_data: Dictionary = {}) -> void:
	print("enter ", state_id)
	
	if _data.direction is Vector3:
		direction = _data.direction
	if _data.player_node is Player:
		player = _data.player_node
	
	animation_player.play("attack_horizontal_r2l")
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
	if _event.is_action_pressed("attack_horizontal") and !combo:
		combo = true
		animation_player.animation_finished.disconnect(end_combo)
		animation_player.animation_finished.connect(continue_combo)

func exit_state() -> void:
	combo = false
	direction = null
	player = null
	timer = 0.0

func end_combo(_str):
	animation_player.animation_finished.disconnect(end_combo)
	switch_state.emit("moving")

func continue_combo(_str):
	animation_player.animation_finished.disconnect(continue_combo)
	switch_state.emit("attack_h2", { direction = direction, player_node = player})
