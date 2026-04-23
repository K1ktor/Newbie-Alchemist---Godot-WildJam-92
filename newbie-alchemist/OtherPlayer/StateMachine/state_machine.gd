extends Node
class_name StateMachine

var _current_state : State 
@export var initial_state : State

func _ready() -> void:
	for c in get_children():
		if c is State:
			c.change_state.connect(change_state)
	if initial_state:
		_current_state = initial_state

func _process(delta: float) -> void:
	if _current_state:
		_current_state.process(delta)

func _physics_process(delta: float) -> void:
	if _current_state:
		_current_state.physics_process(delta)

func change_state(new_state : State):
	if _current_state == new_state:
		return

	_current_state.exit()
	_current_state = new_state
	_current_state.enter()
