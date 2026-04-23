extends StaticBody3D
class_name NPC

@export var visuals: Node3D
@export var dialogue_data: DialogueData
@export var emission_intensity: float = 0.3
@export var dialogue_duration: float = 3.0
@export var print_speed: float = 0.05
@export var fade_duration: float = 0.3
@export var hand_marker: Marker3D
@export var animation_player: AnimationPlayer
@export var drink_animation: String = "Drinking"

@onready var label_3d: Label3D = $DialogueLabel3D/Label3D
@onready var marker_3d: Marker3D = $Area3D/Marker3D
@onready var effects: Effects = $Effects
@onready var typewriter_sound: AudioStreamPlayer3D = $type_writer
@onready var shop_bell: AudioStreamPlayer3D = $shop_bell


var typewriter_pitch_vary: float = 0.1

var item_on_table: Pickable
var is_talking: bool = false

var _meshes: Array[MeshInstance3D] = []
var _full_text: String = ""
var _char_index: int = 0
var _is_drinking: bool = false
var _wanted_potion: NPCPotionRequest = null

var _hide_timer: Timer
var _print_timer: Timer

signal dialogue_finished

func _ready():
	visuals.visible = false
	label_3d.visible = false

	for child in visuals.get_children():
		_meshes.append(child)

	_hide_timer = Timer.new()
	_hide_timer.one_shot = true
	_hide_timer.timeout.connect(_on_hide_timer_timeout)
	add_child(_hide_timer)

	_print_timer = Timer.new()
	_print_timer.one_shot = false
	_print_timer.timeout.connect(_on_print_timer_timeout)
	add_child(_print_timer)

	if animation_player:
		animation_player.animation_finished.connect(_on_animation_finished)

	animation_player.play("enter")
	await  animation_player.animation_finished
	_pick_wanted_potion()

func _pick_wanted_potion():
	if dialogue_data and dialogue_data.potion_requests.size() > 0:
		_wanted_potion = dialogue_data.potion_requests.pick_random()
		_start_dialogue(_resolve_line())

func _process(_delta: float) -> void:
	if _is_drinking and item_on_table and hand_marker:
		item_on_table.global_position = hand_marker.global_position
		item_on_table.global_rotation = hand_marker.global_rotation
		item_on_table.process_mode = Node.PROCESS_MODE_DISABLED

func interact():
	if is_talking or not dialogue_data or dialogue_data.line == "":
		return
	is_talking = true
	unhighlight()

	if item_on_table and item_on_table.data and item_on_table is Potion:
		_is_drinking = true
		animation_player.play(drink_animation)
	else:
		_start_dialogue(_resolve_line())

func _resolve_line() -> String:
	if _is_wanted_potion_on_table():
		Events.correct_potion.emit()
		var t = _wanted_potion
		_pick_wanted_potion()
		return t.thank_you_line if t.thank_you_line != "" else dialogue_data.line

	if item_on_table and item_on_table.data and item_on_table.data.id != "":
		if dialogue_data.reaction_table:
			var response = dialogue_data.reaction_table.get_response_for(item_on_table.data.id)
			if response != "":
				if item_on_table is Potion:
					return response + " That's not what I wanted."
				return response

	if _wanted_potion:
		return _wanted_potion.request_line
	return dialogue_data.line

func _is_wanted_potion_on_table() -> bool:
	if not _wanted_potion or not item_on_table or not item_on_table.data:
		return false
	return item_on_table.data.id == _wanted_potion.potion_id

func _on_animation_finished(anim_name: String):
	if anim_name != drink_animation:
		return
	_is_drinking = false
	var line = _resolve_line()
	var item_id = item_on_table.data.id

	if item_on_table:
		item_on_table.disapear()
		item_on_table = null

	_wanted_potion = null

	effects.apply_effect(item_id)
	_start_dialogue(line)

func _start_dialogue(line: String):
	_full_text = line
	_char_index = 0
	label_3d.modulate.a = 1.0
	label_3d.text = ""
	label_3d.visible = true
	_print_timer.start(print_speed)

func _on_print_timer_timeout():
	if _char_index < _full_text.length():
		_char_index += 1
		label_3d.text = _full_text.substr(0, _char_index)

		if typewriter_sound:
			typewriter_sound.pitch_scale = randf_range(1.0 - typewriter_pitch_vary, 1.0 + typewriter_pitch_vary)
			typewriter_sound.play()
	else:
		_print_timer.stop()
		_hide_timer.start(dialogue_duration)

func _on_hide_timer_timeout():
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property(label_3d, "modulate:a", 0.0, fade_duration)
	tween.tween_property(label_3d, "outline_modulate:a", 0.0, fade_duration)
	tween.tween_callback(_on_fade_finished)

func _on_fade_finished():
	label_3d.visible = false
	label_3d.text = ""
	label_3d.modulate.a = 1.0
	label_3d.outline_modulate.a = 1.0
	is_talking = false
	dialogue_finished.emit()

func highlight():
	if is_talking:
		return
	for mesh in _meshes:
		_apply_highlight(mesh)

func unhighlight():
	for mesh in _meshes:
		for i in mesh.mesh.get_surface_count():
			mesh.set_surface_override_material(i, null)

func _apply_highlight(mesh: MeshInstance3D):
	if not mesh.mesh:
		return
	for i in mesh.mesh.get_surface_count():
		var mat = mesh.mesh.surface_get_material(i)
		if not mat or not mat is StandardMaterial3D:
			continue
		var highlight_mat: StandardMaterial3D = mat.duplicate()
		highlight_mat.emission_enabled = true
		highlight_mat.emission = highlight_mat.albedo_color
		highlight_mat.emission_energy_multiplier = emission_intensity
		mesh.set_surface_override_material(i, highlight_mat)

func leave() -> void:
	set_process(false)
	set_physics_process(false)

	animation_player.play("leave")
	await animation_player.animation_finished
	Events.npc_left.emit()
	
	queue_free()

func _on_area_3d_body_entered(body: Pickable) -> void:
	if item_on_table:
		return
	body.freeze = true
	body.global_position = marker_3d.global_position
	item_on_table = body

func _on_area_3d_body_exited(body: Pickable) -> void:
	if not animation_player.is_playing() and body == item_on_table:
		item_on_table = null


func _on_effects_effect_finished() -> void:
	leave()
