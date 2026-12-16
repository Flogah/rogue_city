@tool
extends Area3D
class_name Item

enum pickup_type {
	house,
	lamp,
	plant
}

@export var type: pickup_type:
	set(new_value):
		type = new_value
		if Engine.is_editor_hint():
			update_visuals()

var resource_dict:Dictionary = {
	pickup_type.house: "res://scenes/town/example_structures/super_house.tres",
	pickup_type.lamp: "res://scenes/town/example_structures/super_lamps.tres",
	pickup_type.plant: "res://scenes/town/example_structures/super_plants.tres",
}

var color_dict:Dictionary = {
	pickup_type.house: Color.ORANGE,
	pickup_type.lamp: Color.WHITE_SMOKE,
	pickup_type.plant: Color.GREEN,
}

@onready var town_data: TownData = preload("res://scripts/town_data/town_data_1.tres")
@onready var mesh: Node3D = $mesh
@onready var light: OmniLight3D = $OmniLight3D
@onready var mesh_instance: MeshInstance3D = $mesh/MeshInstance3D

func _ready() -> void:
	body_entered.connect(collect)
	if not Engine.is_editor_hint():
		update_visuals()

func collect(body) -> void:
	if body is Player:
		if add_resource(load(resource_dict.get(type)), 1):
			town_data.save_town()
			queue_free()

func add_resource(supstruct: SuperStructure, amount: int = 1) -> bool:
	if !town_data.town_resources.has(supstruct):
		return false
	var result: int = town_data.town_resources.get(supstruct)
	result += amount
	town_data.town_resources.set(supstruct, result)
	return true

func update_visuals(res_type: pickup_type = type):
	light.light_color = color_dict.get(res_type)
	var mesh_mat:StandardMaterial3D = StandardMaterial3D.new()
	mesh_mat.albedo_color = color_dict.get(res_type)
	mesh_instance.set_surface_override_material(0, mesh_mat)
