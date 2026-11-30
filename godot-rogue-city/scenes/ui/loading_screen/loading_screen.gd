extends CanvasLayer

@export var threaded_loader: ThreadedLoader
@export var animation_player: AnimationPlayer
@onready var target_scene_name_label: Label = %TargetSceneNameLabel
@onready var progress_bar: ProgressBar = %ProgressBar

func load_scene(path:String):
	show_loading_screen()
	threaded_loader.load_async(path, _on_load_finished, _on_progress_updated)

func _on_load_finished(loaded_resource: Resource):
	if not loaded_resource:
		printerr("No resource loaded.")
	
	var target_scene: PackedScene = loaded_resource as PackedScene
	if target_scene:
		print("Loading successful.")
		hide_loading_screen()

func _on_progress_updated(progress_percentage: float):
	print("Loading... " + str(progress_percentage * 100.0) + "%")
	progress_bar.value = progress_percentage * 100.0

func show_loading_screen():
	show()
	animation_player.play_backwards("blend_in")

func hide_loading_screen():
	animation_player.play("blend_in")
	await animation_player.animation_finished
	hide()
