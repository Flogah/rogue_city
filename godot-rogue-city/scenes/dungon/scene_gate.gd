extends Node3D

signal portal_entered

@export_file var target_scene_path: String

@export var hover_height: float = 0.3
@export var hover_duration: float = 0.8

@onready var arrow: Node3D = $Arrow
@onready var portal_area: Area3D = $PortalArea

func _ready() -> void:
	portal_area.body_entered.connect(_on_body_entered)
	
	var start_position = arrow.position

	var tween = create_tween()
	tween.set_loops()

	tween.tween_property(
		arrow,
		"position:y",
		start_position.y + hover_height,
		hover_duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(
		arrow,
		"position:y",
		start_position.y,
		hover_duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		portal_entered.emit()
		var target_scene: PackedScene = load(target_scene_path)
		get_tree().change_scene_to_packed.call_deferred(target_scene)
