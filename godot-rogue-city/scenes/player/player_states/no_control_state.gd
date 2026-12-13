extends State

@export var player: Player

func enter_state(_data: Dictionary = {}) -> void:
	player.can_attack = false
	player.velocity = Vector3.ZERO
