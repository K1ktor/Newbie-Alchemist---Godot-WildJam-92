extends Node3D
class_name PipContainer

@export var filled_material: StandardMaterial3D
@export var empty_material: StandardMaterial3D
@export var light_energy_on: float = 0.3
@export var tween_duration: float = 0.2

@onready var pips: Array[Node3D] = [$Pip2, $Pip3]

func _ready() -> void:
	for pip in pips:
		var mesh = pip.get_node("PipMesh")
		mesh.material_override = empty_material.duplicate()

func update_pips(count: int):
	for i in pips.size():
		set_pip(pips[i], i < count)

func set_pip(pip: Node3D, filled: bool):
	var mesh = pip.get_node("PipMesh")
	var light = pip.get_node("PipLight")

	var tween = create_tween()
	tween.set_parallel(true) 

	tween.tween_method(
		func(value: float): light.light_energy = value,
		light.light_energy,
		light_energy_on if filled else 0.0,
		tween_duration
	)

	var color_from = mesh.material_override.albedo_color
	var color_to = filled_material.albedo_color if filled else empty_material.albedo_color
	tween.tween_property(mesh.material_override, "albedo_color",
		color_to,
		tween_duration)

	if filled:
		var scale_tween = create_tween()
		scale_tween.tween_property(pip, "scale", Vector3(1.3, 1.3, 1.3), tween_duration * 0.4)
		scale_tween.tween_property(pip, "scale", Vector3(1.0, 1.0, 1.0), tween_duration * 0.6)
