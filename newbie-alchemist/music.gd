extends AudioStreamPlayer

@onready var track1 = preload("res://Assets/Music/v4_1.mp3")
@onready var track2 = preload("res://Assets/Music/v2_1.mp3")

@export var tracks : Array[AudioStream]
var id = 0
var max_id = 0

func _ready() -> void:
	max_id = tracks.size() - 1

func _on_finished() -> void:
	await get_tree().create_timer(4).timeout
	id += 1
	if id > max_id:
		id = 0
	stream = tracks[id]
	play()
