extends State

@export var town_camera: Camera3D
@export var player: Player
@export var town_ui: CanvasLayer

func enter_state(_data: Dictionary = {}) -> void:
	if get_viewport().get_camera_3d() == town_camera:
		give_town_control()
	else:
		CameraHelper.transition_finished.connect(give_town_control)
		CameraHelper.transition_camera(get_player_camera(), town_camera, 2.0)
	player.deactivate()
	town_ui.process_mode = Node.PROCESS_MODE_INHERIT

func exit_state() -> void:
	if CameraHelper.transition_finished.is_connected(give_town_control):
		CameraHelper.transition_finished.disconnect(give_town_control)

func get_player_camera() -> Camera3D:
	return player.camera_arm.camera

func give_town_control():
	town_ui.show()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
