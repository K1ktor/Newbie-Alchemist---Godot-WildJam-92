extends Resource
class_name PickableData

@export var name : String = "name"
@export var id : String = "id"
@export var mesh : Mesh
@export var desrciption : String = "text"
@export var tags: Dictionary[String, int] = {}
@export var sound: AudioStream = preload("res://Assets/Sounds/cauldron.mp3")
