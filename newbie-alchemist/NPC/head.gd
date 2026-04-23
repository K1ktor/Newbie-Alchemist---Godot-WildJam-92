extends MeshInstance3D

var player : Player
var wished_position : Vector3

var leaving = false

@export var head_meshes : Array[Mesh]

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	wished_position = player.global_position
	mesh = head_meshes.pick_random()

func _process(delta: float) -> void:
	if leaving:
		return
	
	wished_position = wished_position.move_toward(player.global_position, delta * 1.5)
	look_at(wished_position)


func _on_effects_effect_finished() -> void:
	leaving = true
