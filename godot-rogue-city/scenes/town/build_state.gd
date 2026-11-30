extends State

var super_structure: SuperStructure
var current_structure: Structure
var current_preview_structure_node: StructureCollision
var projected_mouse_position: Vector3 = Vector3.ZERO

@export var preview_node: Node3D
@export var preview_container: Node3D
@export var colliding_overlay_material: Material
@export var town_manager: TownManager
@export var town_ui: CanvasLayer

func enter_state(_data: Dictionary = {}) -> void:
	if !_data.has("super_structure"):
		printerr("No super structure found.")
		switch_state.emit("manage")
		return
	
	super_structure = _data.get("super_structure")
	if super_structure:
		var structure: Structure = super_structure.get_structure()
		update_preview(structure)

func update(_delta: float) -> void:
	if not current_preview_structure_node:
		return
	
	var collision = CameraHelper.get_mouse_collision([current_preview_structure_node.static_collision.get_rid()])
	if collision:
		projected_mouse_position = collision.position
		var possible_structure = collision.collider.get_parent()
		collision.set("structure", town_manager.get_structure_from_node(possible_structure))
		var new_structure = super_structure.get_structure(collision)
		if new_structure != current_structure:
			update_preview(new_structure)
	
	handle_preview_input()
	hint_collision()

func handle_input(_event: InputEvent) -> void:
	if _event.is_action_pressed("confirm") and current_preview_structure_node.can_place():
		town_manager.build_structure(current_structure, preview_node.transform)
		town_manager.spend_resource(super_structure)
		switch_state.emit("manage")
	if _event.is_action_pressed("cancel"):
		switch_state.emit("manage")

func exit_state() -> void:
	reset_values()
	update_preview()

func reset_values():
	super_structure = null
	current_structure = null

func update_preview(struct: Structure = null):
	for child in preview_container.get_children():
		preview_container.remove_child(child)
		child.queue_free()
	if !struct:
		return
	var new_preview:StructureCollision = struct.model.instantiate()
	preview_container.add_child(new_preview)
	current_structure = struct
	current_preview_structure_node = new_preview
	
	var meshes = get_meshes(current_preview_structure_node)
	for mesh:MeshInstance3D in meshes:
		apply_overlay_material(mesh)

func handle_preview_input() -> void:
	if town_ui.snapping:
		position_preview_snapped(projected_mouse_position)
	else:
		position_preview(projected_mouse_position)
	
	if town_ui.snapping:
		if Input.is_action_just_pressed("rotate_structure_left"):
			rotate_preview_snapped(45.0)
		if Input.is_action_just_pressed("rotate_structure_right"):
			rotate_preview_snapped(-45.0)
	else:
		if Input.is_action_pressed("rotate_structure_left"):
			rotate_preview(1.5)
		if Input.is_action_pressed("rotate_structure_right"):
			rotate_preview(-1.5)

func position_preview(pos: Vector3):
	preview_node.global_position = pos
	if current_structure.align_with_surface_normal:
		var normal = CameraHelper.get_mouse_collision([current_preview_structure_node.static_collision.get_rid()]).normal
		##Draw3d.line(CameraHelper.get_projected_mouse_position(), CameraHelper.get_projected_mouse_position() + normal * 2.0, Color.RED, 1)
		##print(normal)
		preview_node.global_transform = align_with_y(preview_node.global_transform, normal)
	else:
		preview_node.global_transform = align_with_y(preview_node.global_transform, Vector3.UP)

func position_preview_snapped(pos: Vector3):
	position_preview(pos)
	# wall positioning doesn't work properly if snapped
	# for future: create a new grid along the projected surface
	if !current_structure.align_with_surface_normal:
		preview_node.global_position = preview_node.global_position.snapped(Vector3.ONE)

func rotate_preview(deg: float):
	# rotate around the up, so it works no matter where the structure is pointing
	preview_node.rotate(preview_node.global_transform.basis.y, deg_to_rad(deg))

func rotate_preview_snapped(deg: float):
	rotate_preview(deg)
	preview_node.rotation_degrees.y = snappedf(preview_node.rotation_degrees.y, 45.0)

# to extract just the meshinstances from a scene
# atm just to apply the preview shader
func get_meshes(model_node:StructureCollision):
	var mesh_instances:Array = []
	var model_node_children: Array = model_node.visual.get_children()
	for child in model_node_children:
		if child is MeshInstance3D:
			mesh_instances.append(child)
	return mesh_instances

func apply_overlay_material(mesh: MeshInstance3D):
	# same instance between all overlay materials
	mesh.set_material_overlay(colliding_overlay_material)

func hint_collision():
	if current_preview_structure_node.can_place():
		colliding_overlay_material.set("shader_parameter/Alpha", 0.0)
	else:
		colliding_overlay_material.set("shader_parameter/Alpha", 0.6)

func align_with_y(xform, new_y):
	# if new_y has length of 0, jolt will throw errors
	new_y = new_y.normalized()
	if new_y.is_zero_approx():
		return xform
	
	var ref_z = xform.basis.z.normalized()
	# if the new_y aligns with an axis (like with a straight wall), jolt throws errors
	# also if it is too close to the previous angle, it will throw errors
	if ref_z.is_zero_approx() or absf(ref_z.dot(new_y)) > 0.999:
		# is the basis close to 0.0 or almost the same as the new basis?
		if absf(Vector3.FORWARD.dot(new_y)) < 0.999:
			# if it's almost forward, make it forward
			ref_z = Vector3.FORWARD
		else:
			# default to pointing right
			Vector3.RIGHT
	
	xform.basis.y = new_y
	xform.basis.x = -ref_z.cross(new_y)
	xform.basis.z = xform.basis.x.cross(new_y)
	
	xform.basis = xform.basis.orthonormalized()
	return xform
