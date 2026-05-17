class_name TeamData
extends Resource

enum TeamClass { PEASANTS, KNIGHTS, MAGES, ROGUES, BEASTS, UNDEAD, CELESTIALS }

@export var team_name: String = "Unknown Team"
@export var team_class: TeamClass = TeamClass.KNIGHTS
@export var emblem: String = ""
@export var home_stadium: String = ""
@export var roster: Array = []
@export var wins: int = 0
@export var losses: int = 0
@export var gold: int = 0
@export var lore: String = ""
@export var special_team_ability: String = ""

var _lineup: Array[PlayerData] = []

func get_win_rate() -> float:
	var total := wins + losses
	if total == 0:
		return 0.0
	return float(wins) / float(total)

func get_record_string() -> String:
	return str(wins) + "-" + str(losses)

func add_player(player: PlayerData) -> void:
	roster.append(player)

func remove_player(player: PlayerData) -> void:
	roster.erase(player)

func get_lineup() -> Array[PlayerData]:
	if _lineup.is_empty():
		_build_default_lineup()
	return _lineup

func _build_default_lineup() -> void:
	_lineup.clear()
	var sorted := roster.duplicate()
	sorted.sort_custom(func(a, b): return a.get_batting_power() > b.get_batting_power())
	for p in sorted.slice(0, 9):
		_lineup.append(p)

func get_pitcher() -> PlayerData:
	for p in roster:
		if p.position == PlayerData.Position.PITCHER:
			return p
	return roster[0] if roster.size() > 0 else null

func get_average_level() -> float:
	if roster.is_empty():
		return 1.0
	var total := 0
	for p in roster:
		total += p.level
	return float(total) / float(roster.size())

static func create_rival_team(name: String, avg_level: int, class_type: TeamClass) -> TeamData:
	var team := TeamData.new()
	team.team_name = name
	team.team_class = class_type
	var positions := PlayerData.Position.values()
	for i in 9:
		var npc := PlayerData.new()
		npc.player_name = _random_npc_name()
		npc.position = positions[i % positions.size()]
		npc.level = avg_level + randi_range(-2, 2)
		var stat_base := avg_level + 5
		npc.base_stats = {
			"power": stat_base + randi_range(-3, 3),
			"agility": stat_base + randi_range(-3, 3),
			"magic": stat_base / 2 + randi_range(0, avg_level / 2),
			"stamina": stat_base + randi_range(-2, 2),
			"luck": randi_range(3, 10),
		}
		team.roster.append(npc)
	return team

static func _random_npc_name() -> String:
	var firsts := ["Aldric", "Bramwell", "Cedric", "Dorian", "Edric", "Fenn", "Gavin",
				   "Harlan", "Ivor", "Joran", "Kael", "Loric", "Miren", "Noral", "Osric",
				   "Perrin", "Quill", "Roric", "Sable", "Taren", "Ulric", "Vael", "Wren"]
	var lasts := ["Ashwood", "Blackthorn", "Coldwater", "Duskmantle", "Embervale",
				  "Frostholm", "Grimshaw", "Highvale", "Ironforge", "Jadehaven",
				  "Keldorn", "Lightbane", "Moonshadow", "Nighthollow", "Oakheart"]
	return firsts[randi() % firsts.size()] + " " + lasts[randi() % lasts.size()]
