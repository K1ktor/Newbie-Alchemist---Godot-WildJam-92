extends Node3D
class_name Caouldron

var item_count = 0
var potion : PackedScene = preload("res://Potions/potion.tscn")
var items : Array[PickableData] = []

@onready var spawn_point : Node3D = $Node3D
@onready var pip_container : PipContainer = $PipContainer

@onready var area_3d: Area3D = $Area3D
@onready var lid_mesh: MeshInstance3D = $Sphere_002
@onready var lid: CollisionShape3D = $Sphere_002/Lid/CollisionShape3D

@onready var audio: AudioStreamPlayer3D = $audio

var closed = false

var add_sound : AudioStreamMP3 = preload("res://Assets/Sounds/cauldron_add.mp3")

const POTION_AFFINITIES = {
	"potion_healing":    {"health": 5, "mana": 1},
	"potion_blindness":  {"vision": 5, "curse": 1},
	"potion_levitation": {"air": 5, "mana": 1},
	"potion_ghost":      {"death": 2, "air": 3, "mana": 2},
	"potion_explosion":  {"curse": 5, "death": 2},
	"potion_giant":      {"health": 5, "air": 2},
}

const potion_table = {
	"potion_healing":    preload("res://Potions/PotionData/healing_potion.tres"),
	"potion_blindness":  preload("res://Potions/PotionData/blindness_potion.tres"),
	"potion_levitation": preload("res://Potions/PotionData/levitation_potion.tres"),
	"potion_ghost":      preload("res://Potions/PotionData/ghost_potion.tres"),
	"potion_explosion":  preload("res://Potions/PotionData/explosion_potion.tres"),
	"potion_giant":      preload("res://Potions/PotionData/giant_potion.tres"),
}

func _ready() -> void:
	Events.potion_consumed.connect(reset)
	audio.volume_db = -80
	await get_tree().create_timer(1.0).timeout
	audio.volume_db = 0


func reset(potion : String, ingredients: Array):
	items.clear()
	pip_container.update_pips(0)
	lid_mesh.visible = false
	closed = false
	lid.disabled = true

func _on_area_3d_body_entered(body: Node3D) -> void:
	if closed:
		return

	audio.stream = add_sound
	audio.pitch_scale = randf_range(0.9, 1.1)
	audio.play()

	if body is Pickable:
		items.append(body.data)
		body.disapear()
		pip_container.update_pips(items.size())
		if items.size() >= 2:
			lid.disabled = false
			lid_mesh.visible = true
			closed = true
			spawn_potion()

func sum_tags() -> Dictionary:
	var totals = {}
	for data in items:
		for tag in data.tags:
			totals[tag] = totals.get(tag, 0) + data.tags[tag]
	return totals

func find_best_potion(tag_totals: Dictionary) -> String:
	var scores: Dictionary = {}

	for potion_id in POTION_AFFINITIES:
		var score = 0
		for tag in POTION_AFFINITIES[potion_id]:
			score += tag_totals.get(tag, 0) * POTION_AFFINITIES[potion_id][tag]
		scores[potion_id] = score

	var sorted = scores.keys()
	sorted.sort_custom(func(a, b): return scores[a] > scores[b])

	var best = sorted[0]
	var runner_up = sorted[1]

	if scores[best] == scores[runner_up]:
		var tied = sorted.filter(func(p): return scores[p] == scores[best])
		best = tied[randi() % tied.size()]

	return best

func spawn_potion():
	var potion_to_spawn = find_best_potion(sum_tags())
	var ingredient_names = items.map(func(data): return data.name)

	items.clear()

	var temp : Potion = potion.instantiate()
	temp.data = potion_table.get(potion_to_spawn)
	temp.ingredients = ingredient_names
	add_child(temp)
	temp.global_position = spawn_point.global_position
