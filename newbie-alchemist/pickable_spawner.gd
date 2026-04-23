extends Node3D
class_name PickableSpawner

@export var data : PickableData
@onready var pickable : PackedScene = preload("res://PickUpSystem/ResourceBasedItems/Pickable.tscn")
var current : Pickable

func _ready() -> void:
	spawn_pickable("", [])
	Events.potion_consumed.connect(spawn_pickable)

func spawn_pickable(p : String, i : Array):
	if is_instance_valid(current):
		current.disapear()
	var temp : Pickable = pickable.instantiate()
	temp.data = data
	add_child(temp)
	current = temp
