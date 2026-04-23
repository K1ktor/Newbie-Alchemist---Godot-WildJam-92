extends Control

@onready var master_slider: HSlider = $VBoxContainer/PanelContainer/VBoxContainer/Master/HSlider
@onready var music_slider: HSlider = $VBoxContainer/PanelContainer/VBoxContainer/music/HSlider
@onready var sfx_slider: HSlider = $VBoxContainer/PanelContainer/VBoxContainer/SFX/HSlider
@onready var fullscreen_toggle: CheckBox = $VBoxContainer/PanelContainer3/VBoxContainer/music/HSlider
@onready var sensitivity_slider: HSlider = $VBoxContainer/PanelContainer2/VBoxContainer/music/HSlider
@onready var s: AudioStreamPlayer = $change_sound

func _ready() -> void:
	# Populate UI from saved values — set_block_signals prevents
	# value_changed from firing before we connect our own handlers.
	master_slider.set_block_signals(true)
	music_slider.set_block_signals(true)
	sfx_slider.set_block_signals(true)
	sensitivity_slider.set_block_signals(true)

	master_slider.value      = SettingsManager.master_volume
	music_slider.value       = SettingsManager.music_volume
	sfx_slider.value         = SettingsManager.sfx_volume
	fullscreen_toggle.button_pressed = SettingsManager.fullscreen
	sensitivity_slider.value = SettingsManager.sensitivity

	master_slider.set_block_signals(false)
	music_slider.set_block_signals(false)
	sfx_slider.set_block_signals(false)
	sensitivity_slider.set_block_signals(false)

	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)
	sensitivity_slider.value_changed.connect(_on_sensitivity_changed)

func _on_master_changed(value: float) -> void:
	SettingsManager.master_volume = value
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(value))
	SettingsManager.save_settings()
	play_sound()

func _on_music_changed(value: float) -> void:
	SettingsManager.music_volume = value
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(value))
	SettingsManager.save_settings()
	play_sound()

func _on_sfx_changed(value: float) -> void:
	SettingsManager.sfx_volume = value
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(value))
	SettingsManager.save_settings()
	play_sound()

func _on_fullscreen_toggled(value: bool) -> void:
	SettingsManager.fullscreen = value
	if value:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	SettingsManager.save_settings()
	play_sound()

func _on_sensitivity_changed(value: float) -> void:
	SettingsManager.sensitivity = value
	Events.sensitivity_changed.emit(value)
	SettingsManager.save_settings()
	play_sound()

func play_sound() -> void:
	if s.playing:
		return
	s.play()
