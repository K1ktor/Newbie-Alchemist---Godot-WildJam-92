extends State

var player : Player

@export var move_state : State

var tourge : float = 8

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")

func physics_process(delta : float) -> void:
	var dir = Input.get_vector("left", "right", "up", "down")
	if dir != Vector2.ZERO:
		change_state.emit(move_state)
		return

	player.velocity.x = lerp(player.velocity.x, 0.0, delta * tourge)
	player.velocity.z = lerp(player.velocity.z, 0.0, delta * tourge)
	player.move_and_slide()
