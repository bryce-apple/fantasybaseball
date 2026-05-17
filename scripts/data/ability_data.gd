class_name AbilityData
extends Resource

enum AbilityType { PASSIVE, ACTIVE_BATTING, ACTIVE_PITCHING, ACTIVE_FIELDING, ACTIVE_BASERUNNING }
enum TargetType { SELF, BALL, ZONE, TEAM }

@export var ability_id: String = ""
@export var ability_name: String = ""
@export var description: String = ""
@export var ability_type: AbilityType = AbilityType.PASSIVE
@export var target: TargetType = TargetType.SELF
@export var cooldown_innings: int = 0
@export var magic_cost: int = 0
@export var unlock_level: int = 1
@export var icon_path: String = ""
@export var lore: String = ""
@export var effects: Dictionary = {}

var current_cooldown: int = 0

func is_ready() -> bool:
	return current_cooldown == 0

func use() -> bool:
	if not is_ready():
		return false
	current_cooldown = cooldown_innings
	return true

func tick_inning() -> void:
	if current_cooldown > 0:
		current_cooldown -= 1

func get_effect(key: String, default_value: Variant = null) -> Variant:
	return effects.get(key, default_value)

static func get_unlocks_for_level(level: int) -> Array[AbilityData]:
	var unlocks: Array[AbilityData] = []
	for ability in _all_abilities():
		if ability.unlock_level == level:
			unlocks.append(ability)
	return unlocks

static func _all_abilities() -> Array[AbilityData]:
	return [
		create_power_swing(),
		create_magic_pitch(),
		create_iron_defense(),
		create_lucky_break(),
		create_rally_cry(),
		create_steal_wind(),
		create_arcane_strike(),
		create_thunder_smash(),
		create_phantom_step(),
		create_blazing_fastball(),
	]

static func create_power_swing() -> AbilityData:
	var a := AbilityData.new()
	a.ability_id = "power_swing"
	a.ability_name = "Power Swing"
	a.description = "Wind up for a massive swing. +60% power, -30% timing window."
	a.ability_type = AbilityType.ACTIVE_BATTING
	a.target = TargetType.SELF
	a.cooldown_innings = 2
	a.magic_cost = 0
	a.unlock_level = 3
	a.effects = {"power_multiplier": 1.6, "timing_window_multiplier": 0.7}
	a.lore = "They heard the crack three villages over."
	return a

static func create_magic_pitch() -> AbilityData:
	var a := AbilityData.new()
	a.ability_id = "magic_pitch"
	a.ability_name = "Magic Pitch"
	a.description = "Infuse the ball with arcane energy. It curves unpredictably."
	a.ability_type = AbilityType.ACTIVE_PITCHING
	a.target = TargetType.BALL
	a.cooldown_innings = 3
	a.magic_cost = 10
	a.unlock_level = 5
	a.effects = {"curve_factor": 2.5, "speed_bonus": 5.0, "magic_element": "arcane"}
	a.lore = "The ball seems to have opinions about where it's going."
	return a

static func create_iron_defense() -> AbilityData:
	var a := AbilityData.new()
	a.ability_id = "iron_defense"
	a.ability_name = "Iron Defense"
	a.description = "Passive: reduces strikeout chance by 20% and improves contact."
	a.ability_type = AbilityType.PASSIVE
	a.unlock_level = 2
	a.effects = {"strikeout_reduction": 0.20, "contact_bonus": 0.10}
	return a

static func create_lucky_break() -> AbilityData:
	var a := AbilityData.new()
	a.ability_id = "lucky_break"
	a.ability_name = "Lucky Break"
	a.description = "Passive: foul balls have a 15% chance to become fair hits."
	a.ability_type = AbilityType.PASSIVE
	a.unlock_level = 4
	a.effects = {"foul_to_hit_chance": 0.15}
	a.lore = "Some call it skill. Most call it luck."
	return a

static func create_rally_cry() -> AbilityData:
	var a := AbilityData.new()
	a.ability_id = "rally_cry"
	a.ability_name = "Rally Cry"
	a.description = "Restore 30% stamina to all teammates for one inning."
	a.ability_type = AbilityType.ACTIVE_BATTING
	a.target = TargetType.TEAM
	a.cooldown_innings = 6
	a.magic_cost = 20
	a.unlock_level = 8
	a.effects = {"stamina_restore_ratio": 0.30, "duration_innings": 1}
	a.lore = "The crowd goes quiet. Then the team roars back."
	return a

static func create_steal_wind() -> AbilityData:
	var a := AbilityData.new()
	a.ability_id = "steal_wind"
	a.ability_name = "Steal Wind"
	a.description = "Active: next stolen base attempt has guaranteed success if AGI check passes."
	a.ability_type = AbilityType.ACTIVE_BASERUNNING
	a.target = TargetType.SELF
	a.cooldown_innings = 4
	a.unlock_level = 6
	a.effects = {"steal_success_bonus": 0.80}
	return a

static func create_arcane_strike() -> AbilityData:
	var a := AbilityData.new()
	a.ability_id = "arcane_strike"
	a.ability_name = "Arcane Strike"
	a.description = "Channel magic through your bat. Extra damage based on MAG stat."
	a.ability_type = AbilityType.ACTIVE_BATTING
	a.target = TargetType.BALL
	a.cooldown_innings = 3
	a.magic_cost = 15
	a.unlock_level = 7
	a.effects = {"magic_damage_ratio": 0.5, "magic_element": "arcane"}
	return a

static func create_thunder_smash() -> AbilityData:
	var a := AbilityData.new()
	a.ability_id = "thunder_smash"
	a.ability_name = "Thunder Smash"
	a.description = "Legendary. A perfect hit summons a thunderbolt. Guaranteed home run on perfect timing."
	a.ability_type = AbilityType.ACTIVE_BATTING
	a.target = TargetType.BALL
	a.cooldown_innings = 9
	a.magic_cost = 30
	a.unlock_level = 15
	a.effects = {"guaranteed_hr_on_perfect": true, "magic_element": "lightning", "screen_shake": true}
	return a

static func create_phantom_step() -> AbilityData:
	var a := AbilityData.new()
	a.ability_id = "phantom_step"
	a.ability_name = "Phantom Step"
	a.description = "Teleport to any base for one play. Cannot be tagged."
	a.ability_type = AbilityType.ACTIVE_BASERUNNING
	a.target = TargetType.SELF
	a.cooldown_innings = 9
	a.magic_cost = 25
	a.unlock_level = 12
	a.effects = {"teleport_to_base": true, "untouchable": true}
	a.lore = "The fielders swore he simply vanished."
	return a

static func create_blazing_fastball() -> AbilityData:
	var a := AbilityData.new()
	a.ability_id = "blazing_fastball"
	a.ability_name = "Blazing Fastball"
	a.description = "Active: throw a pitch so fast it leaves a fire trail. Halves batter timing window."
	a.ability_type = AbilityType.ACTIVE_PITCHING
	a.target = TargetType.BALL
	a.cooldown_innings = 3
	a.magic_cost = 20
	a.unlock_level = 10
	a.effects = {"speed_multiplier": 1.8, "timing_window_multiplier": 0.5, "magic_element": "fire", "visual_trail": "fire"}
	a.lore = "They say you can smell the smoke before you see the pitch."
	return a
