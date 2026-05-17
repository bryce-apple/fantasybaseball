class_name ShopController
extends Node

signal item_purchased(item: ItemData)
signal item_sold(item: ItemData, gold_received: int)
signal shop_closed

var shop_inventory: Array[ItemData] = []
var shopkeeper: NpcData = null

func setup(npc: NpcData) -> void:
	shopkeeper = npc
	shop_inventory = npc.shop_inventory.duplicate()

func can_afford(item: ItemData) -> bool:
	return GameState.gold >= item.gold_value

func purchase(item: ItemData) -> bool:
	if item not in shop_inventory:
		return false
	if not can_afford(item):
		return false
	GameState.spend_gold(item.gold_value)
	GameState.add_item(item)
	shop_inventory.erase(item)
	emit_signal("item_purchased", item)
	AudioManager.play_sfx("res://assets/audio/sfx/purchase.ogg")
	return true

func sell(item: ItemData) -> bool:
	if item not in GameState.inventory:
		return false
	var sell_value := int(item.gold_value * 0.5)
	GameState.add_gold(sell_value)
	GameState.inventory.erase(item)
	emit_signal("item_sold", item, sell_value)
	AudioManager.play_sfx("res://assets/audio/sfx/sell.ogg")
	return true

func close() -> void:
	emit_signal("shop_closed")
	get_tree().change_scene_to_file("res://scenes/overworld/overworld.tscn")

func get_sell_value(item: ItemData) -> int:
	return int(item.gold_value * 0.5)
