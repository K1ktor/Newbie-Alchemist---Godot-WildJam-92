extends RayCast3D

var _current_target: CollisionObject3D = null
var _held_item: Pickable = null

@onready var pick_up_audio: AudioStreamPlayer3D = $"../../../PickUpAudio"

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("action"):
		if _held_item:
			_held_item.drop()
			_held_item = null
		elif !is_instance_valid(_current_target):
			return
		elif _current_target is Pickable:
			pick_up_audio.pitch_scale = randf_range(1.3, 1.5)
			pick_up_audio.play()
			_current_target.pick_up()
			_held_item = _current_target
			_current_target = null
			return
		elif _current_target is NPC:
			if not _current_target.is_talking:
				_current_target.interact()

	if _held_item:
		if is_instance_valid(_held_item):
			_held_item.follow_target(get_follow_point())
		return

	var collider = get_collider() if is_colliding() else null
	var target = collider if (collider is Pickable or collider is NPC) else null

	if target == _current_target:
		return

	if _current_target and is_instance_valid(_current_target):
		_current_target.unhighlight()
		if _current_target is NPC:
			if _current_target.dialogue_finished.is_connected(_on_npc_dialogue_finished):
				_current_target.dialogue_finished.disconnect(_on_npc_dialogue_finished)

	if target:
		target.highlight()
		if target is NPC:
			target.dialogue_finished.connect(_on_npc_dialogue_finished)

	_current_target = target

func _on_npc_dialogue_finished():
	if _current_target is NPC and is_instance_valid(_current_target):
		_current_target.highlight()

func get_follow_point() -> Vector3:
	var forward_point = global_position + (-global_transform.basis.z * 1.0)
	
	if is_colliding():
		var collision_point = get_collision_point()
		
		var dist_to_collision = global_position.distance_to(collision_point)
		var dist_to_forward = global_position.distance_to(forward_point)
		
		if dist_to_collision < dist_to_forward:
			return collision_point
	
	return forward_point
