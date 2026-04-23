extends Button

@onready var change_sound: AudioStreamPlayer = $"../../../change_sound"

func _on_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main.tscn")


func _on_mouse_entered() -> void:
	change_sound.play()
