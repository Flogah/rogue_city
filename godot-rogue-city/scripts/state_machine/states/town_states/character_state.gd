extends State

@export var player: Player
@export var town_camera: Camera3D
@export var town_ui: CanvasLayer

func enter_state(_data: Dictionary = {}) -> void:
	if _data.is_empty():
		get_player_camera().make_current()
	if get_viewport().get_camera_3d() == get_player_camera():
		give_player_control()
	else:
		CameraHelper.transition_finished.connect(give_player_control)
		CameraHelper.transition_camera(town_camera, get_player_camera(), 2.0)
	town_ui.process_mode = Node.PROCESS_MODE_DISABLED
	town_ui.hide()

func handle_input(_event: InputEvent) -> void:
	if _event.is_action_pressed("switch_to_town_state"):
		switch_state.emit("town")

func exit_state() -> void:
	if CameraHelper.transition_finished.is_connected(give_player_control):
		CameraHelper.transition_finished.disconnect(give_player_control)

func get_player_camera() -> Camera3D:
	return player.camera_arm.camera

func give_player_control():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	player.activate()
