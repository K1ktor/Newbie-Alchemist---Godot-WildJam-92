extends Node3D
class_name CoinSpawner

@export var coin_scene: PackedScene

func _ready() -> void:
	Events.correct_potion.connect(_on_correct_potion)

func _on_correct_potion() -> void:
	print("TES")
	var coin = coin_scene.instantiate()
	add_child(coin)
