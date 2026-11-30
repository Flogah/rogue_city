extends CanvasLayer

@export var threaded_loader: ThreadedLoader
@export var animation_player: AnimationPlayer

func load_scene(path:String):
	threaded_loader.load_async(path, _on_load_finished, _on_progress_updated)

func _on_load_finished(loaded_resource: Resource):
	if not loaded_resource:
		printerr("No resource loaded.")
	
	var target_scene: PackedScene = loaded_resource as PackedScene
	if target_scene:
		print("Loading successful.")

func _on_progress_updated(progress_percentage: float):
	print("Loading... " + str(progress_percentage * 100.0) + "%")
