extends State

@export var player: Player
@export var animation_player: AnimationPlayer

func enter_state(_data: Dictionary = {}) -> void:
	player.can_attack = false
	player.can_move = false
	player.velocity = Vector3.ZERO
	animation_player.play("block")

func handle_input(_event: InputEvent) -> void:
	if _event.is_action_released("block"):
		switch_state.emit("idle")
