extends CenterContainer


func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 1, Color.WHITE)
