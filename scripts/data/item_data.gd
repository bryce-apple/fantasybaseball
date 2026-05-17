class_name ItemData
extends Resource

enum ItemType { BAT, GLOVE, CLEATS, CHARM, CONSUMABLE }
enum Rarity { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }

@export var item_id: String = ""
@export var item_name: String = "Unknown Item"
@export var description: String = ""
@export var item_type: ItemType = ItemType.BAT
@export var rarity: Rarity = Rarity.COMMON
@export var gold_value: int = 10
@export var sprite_path: String = ""
@export var icon_path: String = ""

@export var stat_bonuses: Dictionary = {
	"power": 0,
	"agility": 0,
	"magic": 0,
	"stamina": 0,
	"luck": 0,
}

@export var special_ability_id: String = ""
@export var magic_element: String = ""
@export var lore: String = ""

func get_slot() -> String:
	match item_type:
		ItemType.BAT: return "bat"
		ItemType.GLOVE: return "glove"
		ItemType.CLEATS: return "cleats"
		ItemType.CHARM: return "charm"
		_: return ""

func get_rarity_color() -> Color:
	match rarity:
		Rarity.COMMON: return Color(0.8, 0.8, 0.8)
		Rarity.UNCOMMON: return Color(0.2, 0.8, 0.2)
		Rarity.RARE: return Color(0.2, 0.4, 1.0)
		Rarity.EPIC: return Color(0.6, 0.1, 0.9)
		Rarity.LEGENDARY: return Color(1.0, 0.7, 0.0)
		_: return Color.WHITE

func get_total_stat_bonus() -> int:
	var total := 0
	for v in stat_bonuses.values():
		total += v
	return total

func get_tooltip_text() -> String:
	var lines := [item_name, "", description, ""]
	for stat in stat_bonuses:
		var val: int = stat_bonuses[stat]
		if val != 0:
			var sign_str := "+" if val > 0 else ""
			lines.append(stat.capitalize() + ": " + sign_str + str(val))
	if special_ability_id != "":
		lines.append("")
		lines.append("Special: " + special_ability_id)
	if magic_element != "":
		lines.append("Element: " + magic_element)
	lines.append("")
	lines.append("Value: " + str(gold_value) + "g")
	return "\n".join(lines)

static func create_iron_bat() -> ItemData:
	var item := ItemData.new()
	item.item_id = "iron_bat"
	item.item_name = "Iron Bat"
	item.description = "A heavy bat forged by a village blacksmith."
	item.item_type = ItemType.BAT
	item.rarity = Rarity.COMMON
	item.gold_value = 30
	item.stat_bonuses = {"power": 3, "agility": -1, "magic": 0, "stamina": 0, "luck": 0}
	item.lore = "Wielded by the farmers of the Iron Hills to drive away crows."
	return item

static func create_swift_bat() -> ItemData:
	var item := ItemData.new()
	item.item_id = "swift_bat"
	item.item_name = "Swift Bat"
	item.description = "Light as a feather, fast as a sparrow."
	item.item_type = ItemType.BAT
	item.rarity = Rarity.UNCOMMON
	item.gold_value = 60
	item.stat_bonuses = {"power": 1, "agility": 4, "magic": 0, "stamina": 0, "luck": 0}
	item.lore = "Carved from the enchanted willow of the Whispering Forest."
	return item

static func create_mystic_bat() -> ItemData:
	var item := ItemData.new()
	item.item_id = "mystic_bat"
	item.item_name = "Mystic Bat"
	item.description = "Crackles with arcane energy. Magic swings hit harder."
	item.item_type = ItemType.BAT
	item.rarity = Rarity.RARE
	item.gold_value = 120
	item.stat_bonuses = {"power": 2, "agility": 0, "magic": 5, "stamina": 0, "luck": 0}
	item.special_ability_id = "arcane_strike"
	item.magic_element = "arcane"
	item.lore = "Said to have been used by the great wizard Batilius to win the Enchanted Cup."
	return item

static func create_thunderbolt_bat() -> ItemData:
	var item := ItemData.new()
	item.item_id = "thunderbolt_bat"
	item.item_name = "Thunderbolt Bat"
	item.description = "Legendary bat that summons thunder on a perfect hit."
	item.item_type = ItemType.BAT
	item.rarity = Rarity.LEGENDARY
	item.gold_value = 500
	item.stat_bonuses = {"power": 8, "agility": 2, "magic": 5, "stamina": 0, "luck": 3}
	item.special_ability_id = "thunder_smash"
	item.magic_element = "lightning"
	item.lore = "Forged in the eyrie of the Storm Giants. Only those worthy may grip it."
	return item

static func create_leather_glove() -> ItemData:
	var item := ItemData.new()
	item.item_id = "leather_glove"
	item.item_name = "Leather Glove"
	item.description = "A sturdy fielding glove."
	item.item_type = ItemType.GLOVE
	item.rarity = Rarity.COMMON
	item.gold_value = 25
	item.stat_bonuses = {"power": 0, "agility": 2, "magic": 0, "stamina": 1, "luck": 0}
	return item

static func create_magic_mitt() -> ItemData:
	var item := ItemData.new()
	item.item_id = "magic_mitt"
	item.item_name = "Magic Mitt"
	item.description = "Attracted to balls by a subtle enchantment."
	item.item_type = ItemType.GLOVE
	item.rarity = Rarity.RARE
	item.gold_value = 100
	item.stat_bonuses = {"power": 0, "agility": 3, "magic": 4, "stamina": 0, "luck": 2}
	item.special_ability_id = "magnetic_catch"
	item.lore = "The fingers shimmer with a soft golden light when a ball is near."
	return item

static func create_swift_cleats() -> ItemData:
	var item := ItemData.new()
	item.item_id = "swift_cleats"
	item.item_name = "Swift Cleats"
	item.description = "Enchanted cleats that help you fly around the bases."
	item.item_type = ItemType.CLEATS
	item.rarity = Rarity.UNCOMMON
	item.gold_value = 50
	item.stat_bonuses = {"power": 0, "agility": 5, "magic": 0, "stamina": 0, "luck": 0}
	return item

static func create_lucky_charm() -> ItemData:
	var item := ItemData.new()
	item.item_id = "lucky_charm"
	item.item_name = "Lucky Rabbit's Foot"
	item.description = "Someone's foot, conveniently enchanted."
	item.item_type = ItemType.CHARM
	item.rarity = Rarity.UNCOMMON
	item.gold_value = 40
	item.stat_bonuses = {"power": 0, "agility": 0, "magic": 0, "stamina": 0, "luck": 6}
	item.lore = "The rabbit was very unhappy about this arrangement."
	return item
