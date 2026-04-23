extends Label
@onready var audio_stream_player: AudioStreamPlayer = $"../AudioStreamPlayer"

func _ready() -> void:
	Events.new_potion_discovered.connect(show_text)

func show_text():
	var color = label_settings.font_color
	color.a = 0.0
	label_settings.font_color = color

	audio_stream_player.play()

	var in_tween = create_tween()
	in_tween.tween_method(
		func(value: float):
			var c = label_settings.font_color
			c.a = value
			label_settings.font_color = c,
		0.0, 1.0, 0.5
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	await in_tween.finished

	await get_tree().create_timer(2.0).timeout

	var out_tween = create_tween()
	out_tween.tween_method(
		func(value: float):
			var c = label_settings.font_color
			c.a = value
			label_settings.font_color = c,
		1.0, 0.0, 0.5
	).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
