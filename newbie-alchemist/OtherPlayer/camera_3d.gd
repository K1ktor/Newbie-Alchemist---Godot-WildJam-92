extends Camera3D

func _ready() -> void:
	Events.paused.connect(apply_pause_effect)

func apply_pause_effect(v : bool):
	if v:
		attributes = CameraAttributesPractical.new()
		attributes.dof_blur_far_enabled = true
		attributes.dof_blur_far_distance = 0.01
		attributes.dof_blur_far_transition = 5.0
		attributes.dof_blur_amount = 0.1
	else:
		attributes = null
