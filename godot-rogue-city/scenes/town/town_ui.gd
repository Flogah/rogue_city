extends CanvasLayer

signal snapping_toggled(new_value)

signal structure_selected(structure: Structure)

@export var struct_button_container: HBoxContainer
@export var button_template: PackedScene
@export var grid_label: Label

@export var build_state_machine: StateMachine
@export var town_manager: TownManager
@export var town_state_machine: StateMachine

@export var scene_gate: Area3D

var snapping = false

@onready var button_save: Button = %Button_Save
@onready var button_load: Button = %Button_Load
@onready var button_player_mode: Button = %Button_PlayerMode

func _ready() -> void:
	town_manager.resources_changed.connect(load_structure_inventory)
	
	button_save.pressed.connect(func(): town_manager.backup_structures())
	button_load.pressed.connect(func(): town_manager.reload_structures())
	button_player_mode.pressed.connect(func(): town_state_machine.change_state("player", {"source": self}))
	
	scene_gate.portal_entered.connect(func(): town_manager.backup_structures())
	
	load_structure_inventory()
	snapping_toggled.connect(on_snapping_toggled)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_snapping"):
		snapping = !snapping
		snapping_toggled.emit(snapping)

func load_structure_inventory():
	var buttons = struct_button_container.get_children()
	for button in buttons:
		button.pressed.disconnect(on_structure_selected)
		button.queue_free()
	var resources = town_manager.get_resources()
	for sup:SuperStructure in resources.keys():
		if resources.get(sup) > 0: create_button(sup)

func create_button(super_struct: SuperStructure):
	var new_button:StructureButton = button_template.instantiate()
	new_button.super_structure = super_struct
	struct_button_container.add_child(new_button)
	#new_button.pressed.connect(func(): structure_selected.emit(structure))
	new_button.pressed.connect(on_structure_selected.bind(super_struct))

func on_structure_selected(super_struct: SuperStructure) -> void:
	build_state_machine.change_state("build", {"super_structure": super_struct})
	#selected_super_struct = super_struct
	#selected_struct = super_struct.get_structure()
	#update_preview(super_struct.get_structure())

func on_snapping_toggled(new_value: bool) -> void:
	if new_value:
		grid_label.text = "GRID : AN"
		grid_label.set("theme_override_colors/font_color", Color.RED)
	else:
		grid_label.text = "GRID : AUS"
		grid_label.set("theme_override_colors/font_color", Color.YELLOW)
