extends State

@export var animation_player: AnimationPlayer
@export var player: Player

func enter_state(_data: Dictionary = {}) -> void:
	animation_player.play("RESET")
	player.can_attack = true
	player.can_move = true

func handle_input(_event: InputEvent) -> void:
	if _event.is_action_pressed("attack_horizontal") and player.can_attack:
		switch_state.emit("attack_h1")
	
	if _event.is_action_pressed("attack_vertical") and player.can_attack:
		switch_state.emit("attack_v1")
	
	if _event.is_action_pressed("block") and player.can_attack:
		switch_state.emit("block")
