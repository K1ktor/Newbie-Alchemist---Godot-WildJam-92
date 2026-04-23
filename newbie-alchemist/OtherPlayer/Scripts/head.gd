extends Node3D
class_name PlayerHead

@export var anchor : Marker3D

func _process(delta: float) -> void:
	global_transform = anchor.get_global_transform_interpolated()
