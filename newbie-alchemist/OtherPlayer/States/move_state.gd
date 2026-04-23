extends State
class_name MoveState

var player : Player

@export var idle_state : State

var _bob_time : float = 0.0
var bob_strenght : float = 1.0
var bob_speed : float = 1.0

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")

func physics_process(delta : float) -> void:
	var input_dir = Input.get_vector("left", "right", "up", "down")

	if input_dir == Vector2.ZERO:
		change_state.emit(idle_state)
		return

	var dir := (player.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	player.velocity = dir * player.data.speed
	player.move_and_slide()
