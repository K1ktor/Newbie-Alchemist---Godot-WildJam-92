extends Pickable
class_name Potion

var scale_in_time = 0.3
var float_height = 0.05
var float_time = 3.0

var float_tween : Tween

@onready var audio: AudioStreamPlayer3D = $AudioStreamPlayer3D
var sound : AudioStreamMP3 = preload("res://Assets/Sounds/cauldron.mp3")

var ingredients: Array

func _ready() -> void:
	super._ready()

	tween = create_tween()
	tween.tween_callback(start_floating)

	audio.stream = sound
	audio.pitch_scale = randf_range(0.9,1.1)
	audio.play()

func pick_up():
	super.pick_up()
	if float_tween:
		float_tween.kill()

func disapear():
	super.disapear()
	visible = false
	Events.potion_consumed.emit(data.id, ingredients)

func start_floating() -> void:
	float_tween = create_tween()
	float_tween.set_loops() 

	float_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	var up_pos = position + Vector3.UP * float_height
	var down_pos = position
	
	float_tween.tween_property(self, "position", up_pos, float_time / 2)
	float_tween.tween_property(self, "position", down_pos, float_time / 2)
