class_name PlayerData
extends Resource

enum Position {
	PITCHER,
	CATCHER,
	FIRST_BASE,
	SECOND_BASE,
	THIRD_BASE,
	SHORTSTOP,
	LEFT_FIELD,
	CENTER_FIELD,
	RIGHT_FIELD,
}

enum Handedness { RIGHT, LEFT, SWITCH }

@export var player_name: String = "Unknown"
@export var position: Position = Position.PITCHER
@export var handedness: Handedness = Handedness.RIGHT
@export var level: int = 1
@export var xp: int = 0
@export var stat_points: int = 0
@export var is_player_controlled: bool = false
@export var portrait_path: String = ""
@export var sprite_path: String = ""
@export var lore: String = ""

@export var base_stats: Dictionary = {
	"power": 10,
	"agility": 10,
	"magic": 5,
	"stamina": 10,
	"luck": 5,
}

@export var equipment: Dictionary = {
	"bat": null,
	"glove": null,
	"cleats": null,
	"charm": null,
}

@export var abilities: Array = []

var current_stamina: int = 0

func _init() -> void:
	current_stamina = base_stats.get("stamina", 10)

func get_batting_power() -> float:
	var power := base_stats.get("power", 10)
	var magic := base_stats.get("magic", 5)
	var bat: ItemData = equipment.get("bat")
	var bonus := 0
	if bat:
		bonus += bat.stat_bonuses.get("power", 0)
	return float(power + bonus) + float(magic) * 0.1

func get_pitch_speed() -> float:
	var power := base_stats.get("power", 10)
	var agility := base_stats.get("agility", 10)
	return float(power) * 0.6 + float(agility) * 0.4

func get_fielding_range() -> float:
	var agility := base_stats.get("agility", 10)
	var glove: ItemData = equipment.get("glove")
	var bonus := 0
	if glove:
		bonus += glove.stat_bonuses.get("agility", 0)
	return float(agility + bonus)

func get_run_speed() -> float:
	var agility := base_stats.get("agility", 10)
	var cleats: ItemData = equipment.get("cleats")
	var bonus := 0
	if cleats:
		bonus += cleats.stat_bonuses.get("agility", 0)
	return float(agility + bonus)

func get_magic_power() -> float:
	var magic := base_stats.get("magic", 5)
	var charm: ItemData = equipment.get("charm")
	var bonus := 0
	if charm:
		bonus += charm.stat_bonuses.get("magic", 0)
	return float(magic + bonus)

func get_luck() -> float:
	return float(base_stats.get("luck", 5))

func drain_stamina(amount: int) -> void:
	current_stamina = max(0, current_stamina - amount)

func restore_stamina(amount: int) -> void:
	current_stamina = min(base_stats.get("stamina", 10), current_stamina + amount)

func stamina_ratio() -> float:
	var max_sta := base_stats.get("stamina", 10)
	if max_sta == 0:
		return 0.0
	return float(current_stamina) / float(max_sta)

func get_position_name() -> String:
	return Position.keys()[position]

func has_ability(ability_id: String) -> bool:
	for a in abilities:
		if a is AbilityData and a.ability_id == ability_id:
			return true
	return false

func get_ability(ability_id: String) -> AbilityData:
	for a in abilities:
		if a is AbilityData and a.ability_id == ability_id:
			return a
	return null
