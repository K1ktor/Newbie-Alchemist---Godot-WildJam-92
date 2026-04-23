extends Node3D
class_name NPCVisuals

@onready var torso: MeshInstance3D = $Torso

@onready var head: MeshInstance3D = $Head
@onready var eyes: MeshInstance3D = $Head/Eyes

@onready var left_hand: MeshInstance3D = $"Left Hand"
@onready var right_hand: MeshInstance3D = $"Right Hand"

@export var skin_list : Array[StandardMaterial3D]
@export var eye_list : Array[StandardMaterial3D]
@export var hair_list : Array[StandardMaterial3D]

func _ready() -> void:
	var i = randi_range(0, skin_list.size() - 1)
	left_hand.mesh.surface_set_material(0, skin_list.get(i))
	right_hand.mesh.surface_set_material(0, skin_list.get(i))
	head.mesh.surface_set_material(0, skin_list.get(i))

	i = randi_range(0, eye_list.size() - 1)
	eyes.mesh.surface_set_material(0, eye_list.get(i))
	eyes.mesh.surface_set_material(1, eye_list.get(i))

	i = randi_range(0, hair_list.size() - 1)
	head.mesh.surface_set_material(1, hair_list.get(i))
