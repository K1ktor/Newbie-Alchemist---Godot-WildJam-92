extends State

var player : Player

@export var idle_state : State

var air_movement : float = 0.2

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")

func enter() -> void:
	player.move_and_slide()

func process(delta : float) -> void:
	pass

func physics_process(delta : float) -> void:
	if player.is_on_floor():
		change_state.emit(idle_state)
		return
	if air_movement > 0:
		var input_dir = Input.get_vector("left", "right", "up", "down")
		var dir := (player.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized() * player.data.speed
		if dir.x != 0:
			player.velocity.x = lerp(player.velocity.x, dir.x, delta * 10 * air_movement)
		if dir.z != 0:
			player.velocity.z = lerp(player.velocity.z, dir.z, delta * 10 * air_movement)

	player.velocity += player.get_gravity() * delta
	player.move_and_slide()

func get_velocity_tilt() -> float:
	return 0.0

func get_landing_tilt() -> float:
	return 0.0
