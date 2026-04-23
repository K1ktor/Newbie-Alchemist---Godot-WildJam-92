extends Node

signal potion_consumed(potion_name : String, ingredients: Array)
signal npc_left()
signal paused(value : bool)
signal sensitivity_changed(value : float)
signal new_potion_discovered()
signal correct_potion()
signal coins_added(val : int)
