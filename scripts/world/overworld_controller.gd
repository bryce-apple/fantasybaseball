class_name OverworldController
extends Node2D

signal location_entered(location_id: String)
signal npc_interacted(npc: NpcData)
signal travel_started(destination: String)

enum OverworldLocation {
	TOWN_SQUARE,
	BLACKSMITH,
	TAVERN,
	STADIUM,
	TRAINING_GROUNDS,
	MYSTIC_SHOP,
	DUNGEON_ENTRANCE,
	ROAD_EAST,
	ROAD_WEST,
}

var player_node: CharacterBody2D = null
var current_location: OverworldLocation = OverworldLocation.TOWN_SQUARE
var available_locations: Array[OverworldLocation] = []
var interactable_npcs: Array = []

func _ready() -> void:
	available_locations = [
		OverworldLocation.TOWN_SQUARE,
		OverworldLocation.BLACKSMITH,
		OverworldLocation.TAVERN,
		OverworldLocation.STADIUM,
		OverworldLocation.TRAINING_GROUNDS,
		OverworldLocation.MYSTIC_SHOP,
	]
	var week := GameState.season.current_week if GameState.season else 1
	if week >= 5:
		available_locations.append(OverworldLocation.DUNGEON_ENTRANCE)
	if week >= 8:
		available_locations.append(OverworldLocation.ROAD_EAST)
	if week >= 12:
		available_locations.append(OverworldLocation.ROAD_WEST)

func enter_location(loc: OverworldLocation) -> void:
	current_location = loc
	emit_signal("location_entered", OverworldLocation.keys()[loc])
	match loc:
		OverworldLocation.STADIUM:
			_try_start_game()
		OverworldLocation.BLACKSMITH:
			_open_shop("blacksmith")
		OverworldLocation.MYSTIC_SHOP:
			_open_shop("mystic")
		OverworldLocation.TAVERN:
			_open_tavern()
		OverworldLocation.TRAINING_GROUNDS:
			_open_training()
		OverworldLocation.DUNGEON_ENTRANCE:
			_enter_dungeon()

func _try_start_game() -> void:
	var game := GameState.season.get_current_game() if GameState.season else null
	if game == null:
		push_warning("No game scheduled this week.")
		return
	GameState.pending_opponent = game.opponent
	GameState.current_stadium = game.stadium
	get_tree().change_scene_to_file("res://scenes/baseball/baseball_field.tscn")

func _open_shop(shop_id: String) -> void:
	GameState.current_phase = GameState.GamePhase.SHOP
	get_tree().change_scene_to_file("res://scenes/world/shop.tscn")

func _open_tavern() -> void:
	get_tree().change_scene_to_file("res://scenes/world/tavern.tscn")

func _open_training() -> void:
	get_tree().change_scene_to_file("res://scenes/world/training_grounds.tscn")

func _enter_dungeon() -> void:
	get_tree().change_scene_to_file("res://scenes/world/dungeon.tscn")

func get_location_name(loc: OverworldLocation) -> String:
	match loc:
		OverworldLocation.TOWN_SQUARE: return "Town Square"
		OverworldLocation.BLACKSMITH: return "Blacksmith"
		OverworldLocation.TAVERN: return "The Rusty Mitt Tavern"
		OverworldLocation.STADIUM: return "Thornwall Arena"
		OverworldLocation.TRAINING_GROUNDS: return "Training Grounds"
		OverworldLocation.MYSTIC_SHOP: return "Mystic Emporium"
		OverworldLocation.DUNGEON_ENTRANCE: return "Darkhollow Dungeon"
		OverworldLocation.ROAD_EAST: return "Eastern Road"
		OverworldLocation.ROAD_WEST: return "Western Road"
		_: return "Unknown"

func get_location_description(loc: OverworldLocation) -> String:
	match loc:
		OverworldLocation.TOWN_SQUARE: return "The heart of the village. Merchants, travelers, and players mill about."
		OverworldLocation.BLACKSMITH: return "Aldric the Smith forges bats and gloves of iron and steel."
		OverworldLocation.TAVERN: return "Rumors and recruits. A good place to find new teammates."
		OverworldLocation.STADIUM: return "The great diamond. Your next game awaits."
		OverworldLocation.TRAINING_GROUNDS: return "Spend time here to improve your stats between games."
		OverworldLocation.MYSTIC_SHOP: return "The old enchantress sells items imbued with strange power."
		OverworldLocation.DUNGEON_ENTRANCE: return "Something lurks below. Legends say the Dragon's Bat rests there."
		OverworldLocation.ROAD_EAST: return "The road to rival territory."
		OverworldLocation.ROAD_WEST: return "A path into the unknown."
		_: return ""
