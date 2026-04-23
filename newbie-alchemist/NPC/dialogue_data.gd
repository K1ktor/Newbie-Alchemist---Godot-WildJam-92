extends Resource
class_name DialogueData

@export var line : String = "text to say"
@export var reaction_table : NPCReactionTable
@export var potion_requests: Array[NPCPotionRequest] = []
