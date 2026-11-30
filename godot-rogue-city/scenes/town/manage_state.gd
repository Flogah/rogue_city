extends State

@export var town_manager: TownManager

func handle_input(_event: InputEvent) -> void:
	if _event.is_action_pressed("confirm"):
		var collider = CameraHelper.get_projected_mouse_collider()
		if town_manager.built_structures_dict.has(collider.get_parent()):
			town_manager.demolish_structure(collider.get_parent())
