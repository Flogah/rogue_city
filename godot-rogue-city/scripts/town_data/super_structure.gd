class_name SuperStructure
extends Resource

@export var group_name: String = &""
@export var default_structure: Structure
@export var variant_on_structure_collision: Dictionary[Structure, Structure]

@export_subgroup("UI")
@export var ui_image: Texture2D

func get_structure(collision:Dictionary = {}) -> Structure:
	if collision.has("structure"):
		var colliding_structure: Structure = collision.get("structure")
		var new_structure: Structure = variant_on_structure_collision.get(colliding_structure)
		if new_structure: return new_structure
	return default_structure
	
	#if !adapt_structures_to_collider:
		#return structures[0]
	#if collision.is_empty():
		#return structures[0]
	
	#if structures.size() == 1:
		#return structures[0]
	
	#if collision.collider.get_parent() is StructureCollision:
		#return structures[1]
	#else:
		#return structures[0]
	
	#var normal:Vector3 = collision.normal
	#var dot = normal.dot(Vector3.UP)
	#print(dot)
	#if dot > 0.99:
		#return structures[0]
	#else:
		#return structures[1]
