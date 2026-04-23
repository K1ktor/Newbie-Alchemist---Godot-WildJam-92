extends Resource
class_name NPCReactionTable

@export var reactions: Array[NPCReaction] = []

func get_response_for(item_id: String) -> String:
	for reaction in reactions:
		if reaction.item_id == item_id:
			return reaction.response
	return ""
