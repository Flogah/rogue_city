extends StaticBody3D

@export var lock_on_visualizer: MeshInstance3D

func lock_on(b: bool):
	lock_on_visualizer.visible = b
