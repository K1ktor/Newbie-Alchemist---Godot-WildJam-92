extends Pickable
@onready var audio_stream_player_3d: AudioStreamPlayer3D = $AudioStreamPlayer3D

func pick_up():
	audio_stream_player_3d.play()
	Events.coins_added.emit(randi_range(1, 4))
	disapear()
