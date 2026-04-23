extends Node3D
class_name Effects

@onready var healing_effect: GPUParticles3D = $healing_effect

@onready var head: MeshInstance3D = $"../Visuals/Head"
@onready var eyes: MeshInstance3D = $"../Visuals/Head/Eyes"
@onready var visuals: Node3D = $"../Visuals"

signal effect_finished

func apply_effect(potion_id : String):
	match potion_id:
		"potion_healing": apply_healing()
		"potion_blindness":  apply_blindness()
		"potion_levitation":  apply_levitation()
		"potion_giant":  apply_giant()
		"potion_ghost": apply_ghost()
		"potion_explosion": apply_explosion()

func apply_healing() -> void:
	healing_effect.restart()
	healing_effect.emitting = true

	await get_tree().create_timer(3.0).timeout

	effect_finished.emit()

func apply_ghost() -> void:
	var meshes: Array[MeshInstance3D] = []
	for child in visuals.get_children():
		if child is MeshInstance3D:
			meshes.append(child)

	var ghost_materials: Array[StandardMaterial3D] = []
	for mesh in meshes:
		var mat = mesh.mesh.surface_get_material(0).duplicate() as StandardMaterial3D
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color.a = 1.0 
		mesh.material_override = mat
		ghost_materials.append(mat)

	await get_tree().process_frame
	await get_tree().process_frame

	var in_tween = create_tween().set_parallel(true)
	for mat in ghost_materials:
		var color_to = Color(mat.albedo_color.r, mat.albedo_color.g, mat.albedo_color.b, 0.3)
		in_tween.tween_property(mat, "albedo_color", color_to, 2.0)\
			.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	await in_tween.finished

	await get_tree().create_timer(5.0).timeout

	effect_finished.emit()

func apply_levitation() -> void:
	var tween = create_tween()
	tween.tween_property(owner, "position:y", owner.position.y + 0.5, 1.0)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	await tween.finished
	var float_tween = create_tween().set_loops()
	float_tween.tween_property(owner, "position:y", owner.position.y + 0.3, 1.2)\
		.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	float_tween.tween_property(owner, "position:y", owner.position.y - 0.3, 1.2)\
		.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(5.0).timeout

	effect_finished.emit()

func apply_giant() -> void:
	var tween = create_tween()
	tween.tween_property(owner, "scale", Vector3(1.6,1.6,1.6), 1.2)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	await get_tree().create_timer(5.0).timeout

	effect_finished.emit()

func apply_blindness() -> void:
	var original_material = eyes.material_override
	var blind_material = StandardMaterial3D.new()
	blind_material.albedo_color = Color.GRAY
	eyes.material_override = blind_material
	await get_tree().create_timer(3.0).timeout

	effect_finished.emit()

func apply_explosion() -> void:
	var global_pos = head.global_position
	var rigid = RigidBody3D.new()
	var flying_head = MeshInstance3D.new()
	flying_head.mesh = head.mesh
	flying_head.scale = Vector3(0.3, 0.3, 0.3)
	rigid.add_child(flying_head)
	get_parent().add_child(rigid)
	rigid.global_position = global_pos
	rigid.apply_impulse(Vector3(randf_range(-1.0, 1.0) * 2, 3.0, randf_range(-1.0, 1.0) * 2))
	rigid.apply_torque_impulse(Vector3(randf(), randf(), randf()) * 10.0)
	head.visible = false
	await get_tree().create_timer(4.0).timeout
	rigid.queue_free()
	effect_finished.emit()
