extends State

@export var animation_player: AnimationPlayer
var direction
var player
var timer:float = 0.0

func enter_state(_data: Dictionary = {}) -> void:
	print("enter ", state_id)
	
	if _data.direction is Vector3:
		direction = _data.direction
	if _data.player_node is Player:
		player = _data.player_node
	
	animation_player.play("attack_horizontal_l2r")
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

func exit_state() -> void:
	direction = null
	player= null
	timer = 0.0

func end_combo(_str):
	animation_player.animation_finished.disconnect(end_combo)
	switch_state.emit("moving")
