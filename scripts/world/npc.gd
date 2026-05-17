class_name NpcData
extends Resource

enum NpcRole { SHOPKEEPER, RECRUITABLE_PLAYER, QUEST_GIVER, TRAINER, INNKEEPER, RIVAL }

@export var npc_id: String = ""
@export var npc_name: String = ""
@export var role: NpcRole = NpcRole.SHOPKEEPER
@export var portrait_path: String = ""
@export var sprite_path: String = ""
@export var dialogue_tree: Dictionary = {}
@export var shop_inventory: Array[ItemData] = []
@export var recruit_cost: int = 0
@export var player_data: PlayerData = null
@export var is_recruited: bool = false
@export var quest_id: String = ""

func get_greeting() -> String:
	var greetings: Dictionary = dialogue_tree.get("greeting", {})
	if greetings.is_empty():
		return "..."
	var keys := greetings.keys()
	return greetings[keys[randi() % keys.size()]]

func can_recruit() -> bool:
	return role == NpcRole.RECRUITABLE_PLAYER and not is_recruited

func recruit() -> bool:
	if not can_recruit():
		return false
	if not GameState.spend_gold(recruit_cost):
		return false
	is_recruited = true
	if player_data:
		GameState.team.add_player(player_data)
	return true

static func create_blacksmith_npc() -> NpcData:
	var npc := NpcData.new()
	npc.npc_id = "aldric_blacksmith"
	npc.npc_name = "Aldric"
	npc.role = NpcRole.SHOPKEEPER
	npc.dialogue_tree = {
		"greeting": {
			0: "Need a bat or glove? I forge 'em strong.",
			1: "The forge is hot today. Good day for steel.",
			2: "Every champion needs good equipment. What'll it be?",
		}
	}
	npc.shop_inventory = [
		ItemData.create_iron_bat(),
		ItemData.create_swift_bat(),
		ItemData.create_leather_glove(),
		ItemData.create_swift_cleats(),
	]
	return npc

static func create_mystic_npc() -> NpcData:
	var npc := NpcData.new()
	npc.npc_id = "seraphina_mystic"
	npc.npc_name = "Seraphina"
	npc.role = NpcRole.SHOPKEEPER
	npc.dialogue_tree = {
		"greeting": {
			0: "The stars told me you'd come. I've saved something special.",
			1: "Magic is just physics that hasn't been written down yet.",
			2: "That bat you carry... I sense untapped potential.",
		}
	}
	npc.shop_inventory = [
		ItemData.create_mystic_bat(),
		ItemData.create_magic_mitt(),
		ItemData.create_lucky_charm(),
	]
	return npc

static func create_tavern_recruit(level: int) -> NpcData:
	var npc := NpcData.new()
	npc.npc_id = "tavern_recruit_" + str(randi())
	npc.role = NpcRole.RECRUITABLE_PLAYER
	var recruit_player := PlayerData.new()
	recruit_player.player_name = TeamData._random_npc_name()
	recruit_player.level = level
	var stat_base := level + 5
	recruit_player.base_stats = {
		"power": stat_base + randi_range(-2, 4),
		"agility": stat_base + randi_range(-2, 4),
		"magic": randi_range(2, level + 3),
		"stamina": stat_base + randi_range(-1, 3),
		"luck": randi_range(3, 8),
	}
	npc.player_data = recruit_player
	npc.npc_name = recruit_player.player_name
	npc.recruit_cost = level * 15 + 20
	npc.dialogue_tree = {
		"greeting": {
			0: "I hear you need players. I've got skills.",
			1: "Buy me a round and I'll consider joining your team.",
		}
	}
	return npc
