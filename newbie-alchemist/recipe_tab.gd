extends Control

const ALL_POTIONS = ["potion_healing", "potion_blindness", "potion_levitation", "potion_ghost", "potion_explosion", "potion_giant"]

const POTION_DISPLAY_NAMES = {
	"potion_healing":    "Potion of Healing",
	"potion_blindness":  "Potion of Blindness",
	"potion_levitation": "Potion of Levitation",
	"potion_ghost":      "Potion of Ghost",
	"potion_explosion":  "Potion of Explosion",
	"potion_giant":      "Potion of Giant",
}

const POTION_RECIPES = {
	"potion_healing":    ["Mushroom + Crystal"],
	"potion_blindness":  ["Eyeball + Candle"],
	"potion_levitation": ["Feather + Crystal"],
	"potion_ghost":      ["Feather + Bone"],
	"potion_explosion":  ["Tooth + Bone"],
	"potion_giant":      ["Mushroom + Feather"],
}

var discovered: Dictionary = {}
var selected_potion: String = ""

@onready var potion_list: VBoxContainer = $Panel/HBoxContainer/VBoxContainer2
@onready var recipe_list: VBoxContainer = $Panel/HBoxContainer/VBoxContainer

func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	Events.potion_consumed.connect(_on_potion_consumed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("recipes"):
		if visible:
			hide()
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			show()
			refresh_potion_list()
		get_viewport().set_input_as_handled()

func _on_potion_consumed(potion_id: String, ingredients: Array) -> void:
	if potion_id not in discovered:
		discovered[potion_id] = []
		Events.new_potion_discovered.emit()
	if ingredients not in discovered[potion_id]:
		discovered[potion_id].append(ingredients)

func refresh_potion_list() -> void:
	for child in potion_list.get_children():
		child.queue_free()
	for child in recipe_list.get_children():
		child.queue_free()

	for potion_id in ALL_POTIONS:
		var btn = Button.new()
		btn.focus_mode = Control.FOCUS_NONE
		if potion_id in discovered:
			btn.text = POTION_DISPLAY_NAMES[potion_id]
			btn.pressed.connect(func(): show_recipes(potion_id))
		else:
			btn.text = "???"
			btn.disabled = true
		potion_list.add_child(btn)

func show_recipes(potion_id: String) -> void:
	for child in recipe_list.get_children():
		child.queue_free()

	for combo in discovered[potion_id]:
		var label = Label.new()
		label.text = " + ".join(combo) 
		recipe_list.add_child(label)
