extends Marker3D

var player : Player

var sensitivity : float = 0.003

var input_rotation : Vector2 = Vector2.ZERO
var mouse_input : Vector2

var current_tilt_v : float = 0.0
var current_tilt_h : float = 0.0

# Vertical Velocity
var velocity_tilt_amount : float = 0.15      
var velocity_tilt_max : float = deg_to_rad(20) 
var velocity_smoothing : float = 6.0          
var velocity_tilt : float = 0.0

# Landing Effect
var landing_tilt : float = 0.0
var landing_smoothing : float = 12.0
var landing_tilt_max : float = deg_to_rad(-20)
var min_landing_velocity : float = -2
var max_langing_velocity : float = -5

# HeadBob
var bob_tilt_v : float = 0.0
var bob_tilt_h : float = 0.0
var bob_time : float = 0.0
var bob_strenght : float = 0.5
var bob_speed : float = 15.0
var bob_smoothing : float = 1.0

var velocity_before_landing : float = 0.0
var was_on_floor : bool = false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Events.sensitivity_changed.connect(change_sens)
	player = get_parent()
	player.is_on_floor()

func change_sens(val : float):
	sensitivity = 0.003 * val

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse_input.x = -event.relative.x * sensitivity
		mouse_input.y = -event.relative.y * sensitivity

func _process(delta: float) -> void:
	input_rotation.x = clampf(input_rotation.x + mouse_input.y, deg_to_rad(-90), deg_to_rad(90))
	input_rotation.y += mouse_input.x

	if player.state_machine._current_state is MoveState:
		bob_time += delta
	else:
		bob_time = 0

	var final_pitch := input_rotation.x + _get_vertical_tilt(delta)
	var final_yaw := input_rotation.y + _get_horizontal_tilt(delta)

	transform.basis = Basis.from_euler(Vector3(final_pitch, 0.0, 0.0))
	player.global_transform.basis = Basis.from_euler(Vector3(0.0, final_yaw, 0.0))
	
	mouse_input = Vector2.ZERO

func _get_horizontal_tilt(delta : float) -> float:
	if bob_time > 0.0:
		bob_tilt_h = sin(bob_time * bob_speed / 2) * bob_strenght * deg_to_rad(1)
	else:
		bob_tilt_h = lerp(bob_tilt_h, 0.0, delta * bob_smoothing)

	current_tilt_h = lerp(current_tilt_h, bob_tilt_h, delta * 10)
	return current_tilt_h

func _get_vertical_tilt(delta : float) -> float:
	var on_floor_now := player.is_on_floor()
	var vy := player.velocity.y

	if !on_floor_now:
		velocity_before_landing = vy
		var target_tilt := clampf(vy * velocity_tilt_amount, -0.5, 1.0)
		target_tilt *= velocity_tilt_max
		velocity_tilt = lerp(velocity_tilt, target_tilt, delta * velocity_smoothing)

	if on_floor_now and not was_on_floor:
		velocity_tilt = 0
		var impact_force = min(velocity_before_landing, 0.0)  # only falling velocity
		if impact_force < min_landing_velocity:
			var factor = max_langing_velocity / max(max_langing_velocity, impact_force)
			landing_tilt = landing_tilt_max * factor

	if bob_time > 0.0:
		bob_tilt_v = sin(bob_time * bob_speed) * bob_strenght * deg_to_rad(1)
	else:
		bob_tilt_v = lerp(bob_tilt_v, 0.0, delta * bob_smoothing)

	was_on_floor = on_floor_now
	landing_tilt = lerp(landing_tilt, 0.0, delta * landing_smoothing)
	current_tilt_v = lerp(current_tilt_v, landing_tilt - velocity_tilt - bob_tilt_v, delta * 10)
	return current_tilt_v
