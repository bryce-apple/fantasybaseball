extends Control

signal player_selected(player: PlayerData)
signal closed

@onready var player_list: ItemList = $Panel/PlayerList
@onready var name_label: Label = $Panel/Detail/NameLabel
@onready var position_label: Label = $Panel/Detail/PositionLabel
@onready var level_label: Label = $Panel/Detail/LevelLabel
@onready var stats_label: Label = $Panel/Detail/StatsLabel
@onready var abilities_label: Label = $Panel/Detail/AbilitiesLabel
@onready var close_button: Button = $Panel/CloseButton

var _selected_player: PlayerData = null

func _ready() -> void:
	close_button.pressed.connect(_on_close)
	player_list.item_selected.connect(_on_player_selected)
	_refresh_roster()

func _refresh_roster() -> void:
	player_list.clear()
	for p in GameState.team.roster:
		var label := p.player_name + "  Lv." + str(p.level) + "  " + p.get_position_name()
		player_list.add_item(label)

func _on_player_selected(index: int) -> void:
	if index < 0 or index >= GameState.team.roster.size():
		return
	_selected_player = GameState.team.roster[index]
	name_label.text = _selected_player.player_name
	position_label.text = _selected_player.get_position_name()
	level_label.text = "Level " + str(_selected_player.level)
	var s := _selected_player.base_stats
	stats_label.text = (
		"PWR: " + str(s.get("power", 0)) + "\n" +
		"AGI: " + str(s.get("agility", 0)) + "\n" +
		"MAG: " + str(s.get("magic", 0)) + "\n" +
		"STA: " + str(s.get("stamina", 0)) + "\n" +
		"LCK: " + str(s.get("luck", 0))
	)
	var ab_lines := []
	for ab in _selected_player.abilities:
		if ab is AbilityData:
			ab_lines.append(ab.ability_name)
	abilities_label.text = "\n".join(ab_lines) if ab_lines else "None"
	emit_signal("player_selected", _selected_player)

func _on_close() -> void:
	emit_signal("closed")
	hide()
