extends State

@export var animation_player: AnimationPlayer
@export var player: Player

func enter_state(_data: Dictionary = {}) -> void:
	animation_player.play("RESET")
	player.can_attack = true
	player.can_move = true
