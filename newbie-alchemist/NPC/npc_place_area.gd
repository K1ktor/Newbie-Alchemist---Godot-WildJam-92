extends Area3D
@onready var marker_3d: Marker3D = $Marker3D

var item_on_table : Pickable

func _on_body_entered(body: Pickable) -> void:
	if item_on_table:
		return

	body.freeze = true
	body.global_position = marker_3d.global_position
	item_on_table = body
	return

func _on_body_exited(body: Pickable) -> void:
	if body == item_on_table:
		item_on_table = null
