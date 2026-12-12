extends CanvasLayer

@onready var label: Label = $Label2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if get_tree().get_frame() % 30 == 0:
		var town_data: TownData = preload("res://scripts/town_data/town_data_1.tres")
		var resources_string: String = ""
		for super_struct in town_data.town_resources.keys():
			if super_struct is SuperStructure:
				resources_string += str(town_data.town_resources[super_struct]) + " " + super_struct.group_name + "\n"
		label.text = resources_string
		#print(resources_string)
