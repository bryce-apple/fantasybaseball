extends Node

signal player_leveled_up(new_level: int)
signal xp_gained(amount: int, total: int)
signal item_acquired(item: ItemData)
signal gold_changed(new_total: int)
signal game_saved
signal game_loaded

const SAVE_PATH := "user://savegame.tres"
const XP_BASE := 100
const XP_EXPONENT := 1.5

enum GamePhase {
	MAIN_MENU,
	OVERWORLD,
	TOWN,
	SHOP,
	BASEBALL_GAME,
	CUTSCENE,
}

var current_phase: GamePhase = GamePhase.MAIN_MENU
var player: PlayerData = null
var team: TeamData = null
var season: SeasonData = null
var gold: int = 0
var inventory: Array[ItemData] = []
var current_stadium: String = ""
var pending_opponent: TeamData = null

func _ready() -> void:
	_init_new_game()

func _init_new_game() -> void:
	player = PlayerData.new()
	player.player_name = "Hero"
	player.position = PlayerData.Position.PITCHER
	player.base_stats = {
		"power": 10,
		"agility": 10,
		"magic": 5,
		"stamina": 10,
		"luck": 5,
	}
	player.level = 1
	player.xp = 0
	player.equipment = {
		"bat": null,
		"glove": null,
		"cleats": null,
		"charm": null,
	}
	player.abilities = []

	team = TeamData.new()
	team.team_name = "The Wandering Knights"
	team.emblem = "sword_and_ball"
	team.roster = [player]
	team.wins = 0
	team.losses = 0

	season = SeasonData.new()
	season.current_week = 1
	season.total_weeks = 20
	season.games = []

	gold = 50

func gain_xp(amount: int) -> void:
	var bonus := _calculate_luck_bonus(amount)
	var total := amount + bonus
	player.xp += total
	emit_signal("xp_gained", total, player.xp)
	_check_level_up()

func _calculate_luck_bonus(base_xp: int) -> int:
	var luck := get_effective_stat("luck")
	var chance := luck * 0.5
	if randf() * 100.0 < chance:
		return int(base_xp * 0.25)
	return 0

func _check_level_up() -> void:
	var xp_needed := xp_for_level(player.level + 1)
	while player.xp >= xp_needed and player.level < 50:
		player.xp -= xp_needed
		player.level += 1
		player.stat_points += 3
		_unlock_abilities_for_level(player.level)
		emit_signal("player_leveled_up", player.level)
		xp_needed = xp_for_level(player.level + 1)

func xp_for_level(level: int) -> int:
	return int(XP_BASE * pow(level, XP_EXPONENT))

func _unlock_abilities_for_level(level: int) -> void:
	var unlocks := AbilityData.get_unlocks_for_level(level)
	for ability in unlocks:
		if ability not in player.abilities:
			player.abilities.append(ability)

func get_effective_stat(stat: String) -> int:
	var base: int = player.base_stats.get(stat, 0)
	var bonus := 0
	for slot in player.equipment.values():
		if slot != null:
			bonus += slot.stat_bonuses.get(stat, 0)
	return base + bonus

func add_gold(amount: int) -> void:
	gold += amount
	emit_signal("gold_changed", gold)

func spend_gold(amount: int) -> bool:
	if gold < amount:
		return false
	gold -= amount
	emit_signal("gold_changed", gold)
	return true

func add_item(item: ItemData) -> void:
	inventory.append(item)
	emit_signal("item_acquired", item)

func equip_item(item: ItemData) -> bool:
	if item not in inventory:
		return false
	var slot := item.get_slot()
	var old_item: ItemData = player.equipment.get(slot)
	if old_item != null:
		inventory.append(old_item)
	player.equipment[slot] = item
	inventory.erase(item)
	return true

func save_game() -> void:
	var save_data := {
		"player": _serialize_player(),
		"team": _serialize_team(),
		"season": _serialize_season(),
		"gold": gold,
		"inventory": _serialize_inventory(),
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()
		emit_signal("game_saved")

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return false
	var json_string := file.get_as_text()
	file.close()
	var data = JSON.parse_string(json_string)
	if data == null:
		return false
	_deserialize_game(data)
	emit_signal("game_loaded")
	return true

func _serialize_player() -> Dictionary:
	return {
		"name": player.player_name,
		"position": player.position,
		"level": player.level,
		"xp": player.xp,
		"stat_points": player.stat_points,
		"base_stats": player.base_stats.duplicate(),
	}

func _serialize_team() -> Dictionary:
	return {
		"name": team.team_name,
		"wins": team.wins,
		"losses": team.losses,
	}

func _serialize_season() -> Dictionary:
	return {
		"week": season.current_week,
		"total_weeks": season.total_weeks,
	}

func _serialize_inventory() -> Array:
	var result := []
	for item in inventory:
		result.append(item.item_id)
	return result

func _deserialize_game(data: Dictionary) -> void:
	var p: Dictionary = data.get("player", {})
	player.player_name = p.get("name", "Hero")
	player.level = p.get("level", 1)
	player.xp = p.get("xp", 0)
	player.stat_points = p.get("stat_points", 0)
	player.base_stats = p.get("base_stats", player.base_stats)
	gold = data.get("gold", 50)
	var t: Dictionary = data.get("team", {})
	team.team_name = t.get("name", "The Wandering Knights")
	team.wins = t.get("wins", 0)
	team.losses = t.get("losses", 0)
	var s: Dictionary = data.get("season", {})
	season.current_week = s.get("week", 1)
