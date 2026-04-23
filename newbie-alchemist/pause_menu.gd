extends Control
class_name PauseMenu

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle()

func toggle():
	if visible:
		resume()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		pause()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func pause():
	Events.paused.emit(true)
	show()
	get_tree().paused = true

func resume():
	Events.paused.emit(false)
	hide()
	get_tree().paused = false

func _on_resume_pressed() -> void:
	resume()

func _on_quit_pressed() -> void:
	get_tree().quit()
