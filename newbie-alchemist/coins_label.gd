extends Label

var coins = 0

func _ready() -> void:
	Events.coins_added.connect(add_coins)

func add_coins(val : int):
	coins += val
	text = "Coins: " + str(coins)
	popup()

func popup() -> void:
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.4, 1.4), 0.1)
	tween.tween_property(self, "modulate", Color(1.0, 0.85, 0.0), 0.1)  # flash gold
	await tween.finished

	var tween_back = create_tween()
	tween_back.set_parallel(true)
	tween_back.tween_property(self, "scale", Vector2(1.0, 1.0), 0.2)
	tween_back.tween_property(self, "modulate", Color(1.0, 1.0, 1.0), 0.2)
