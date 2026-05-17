extends Control

signal item_equipped(item: ItemData)
signal item_sold(item: ItemData)
signal closed

@onready var item_list: ItemList = $Panel/ItemList
@onready var item_name_label: Label = $Panel/Detail/NameLabel
@onready var item_desc_label: Label = $Panel/Detail/DescLabel
@onready var item_stats_label: Label = $Panel/Detail/StatsLabel
@onready var equip_button: Button = $Panel/Detail/EquipButton
@onready var sell_button: Button = $Panel/Detail/SellButton
@onready var gold_label: Label = $Panel/GoldLabel
@onready var close_button: Button = $Panel/CloseButton

var _selected_item: ItemData = null

func _ready() -> void:
	equip_button.pressed.connect(_on_equip)
	sell_button.pressed.connect(_on_sell)
	close_button.pressed.connect(_on_close)
	item_list.item_selected.connect(_on_item_selected)
	GameState.gold_changed.connect(_on_gold_changed)
	GameState.item_acquired.connect(_refresh_list)
	_refresh_list()
	_on_gold_changed(GameState.gold)

func _refresh_list(_item: ItemData = null) -> void:
	item_list.clear()
	for item in GameState.inventory:
		item_list.add_item(item.item_name)
		item_list.set_item_custom_fg_color(item_list.item_count - 1, item.get_rarity_color())
	_clear_detail()

func _on_item_selected(index: int) -> void:
	if index < 0 or index >= GameState.inventory.size():
		return
	_selected_item = GameState.inventory[index]
	item_name_label.text = _selected_item.item_name
	item_name_label.modulate = _selected_item.get_rarity_color()
	item_desc_label.text = _selected_item.description
	item_stats_label.text = _selected_item.get_tooltip_text()
	var slot := _selected_item.get_slot()
	equip_button.disabled = slot == ""
	sell_button.disabled = false

func _clear_detail() -> void:
	_selected_item = null
	item_name_label.text = ""
	item_desc_label.text = ""
	item_stats_label.text = ""
	equip_button.disabled = true
	sell_button.disabled = true

func _on_equip() -> void:
	if _selected_item == null:
		return
	GameState.equip_item(_selected_item)
	emit_signal("item_equipped", _selected_item)
	_refresh_list()

func _on_sell() -> void:
	if _selected_item == null:
		return
	var value := int(_selected_item.gold_value * 0.5)
	GameState.add_gold(value)
	GameState.inventory.erase(_selected_item)
	emit_signal("item_sold", _selected_item)
	_refresh_list()

func _on_close() -> void:
	emit_signal("closed")
	hide()

func _on_gold_changed(amount: int) -> void:
	gold_label.text = str(amount) + "g"
