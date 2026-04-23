extends Node3D
class_name NPCSpawner

@onready var npc = preload("res://NPC/npc.tscn")

func _ready() -> void:
	Events.npc_left.connect(spawn_npc)

	spawn_npc()

func spawn_npc():
	await get_tree().create_timer(3).timeout
	var temp = npc.instantiate()
	add_child(temp)
