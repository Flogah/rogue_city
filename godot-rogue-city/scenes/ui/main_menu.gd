extends Control

@export_file("*.tscn") var city_scene_path:String
@export_file("*.tscn") var dungeon_scene_path:String

@export var town_data: TownData

@onready var city_button: Button = %CityButton
@onready var dungeon_button: Button = %DungeonButton
@onready var reset_button: Button = %ResetButton
@onready var exit_button: Button = %ExitButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	city_button.pressed.connect(load_city)
	city_button.grab_focus()
	dungeon_button.pressed.connect(load_dungeon)
	reset_button.pressed.connect(reset_progress)
	exit_button.pressed.connect(close)

func load_city():
	var city_scene: PackedScene = load(city_scene_path)
	get_tree().change_scene_to_packed.call_deferred(city_scene)

func load_dungeon():
	var dungeon_scene: PackedScene = load(dungeon_scene_path)
	get_tree().change_scene_to_packed.call_deferred(dungeon_scene)

func reset_progress():
	town_data.clear_town_data()
	town_data.save_town()

func close():
	get_tree().quit()
