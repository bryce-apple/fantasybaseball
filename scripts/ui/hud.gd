extends CanvasLayer

@onready var score_label: Label = $ScorePanel/ScoreLabel
@onready var inning_label: Label = $ScorePanel/InningLabel
@onready var count_label: Label = $ScorePanel/CountLabel
@onready var outs_label: Label = $ScorePanel/OutsLabel
@onready var xp_bar: ProgressBar = $PlayerPanel/XPBar
@onready var level_label: Label = $PlayerPanel/LevelLabel
@onready var stamina_bar: ProgressBar = $PlayerPanel/StaminaBar
@onready var ability_1_icon: TextureRect = $AbilityPanel/Ability1
@onready var ability_2_icon: TextureRect = $AbilityPanel/Ability2
@onready var base_indicator: Control = $BaseIndicator
@onready var notification_label: Label = $NotificationLabel

var _game: BaseballGame = null
var _notification_tween: Tween = null

func setup(game: BaseballGame) -> void:
	_game = game
	game.score_changed.connect(_on_score_changed)
	game.inning_started.connect(_on_inning_started)
	game.out_recorded.connect(_on_out_recorded)
	game.at_bat_started.connect(_on_at_bat_started)
	game.base_state_changed.connect(_on_base_state_changed)
	GameState.xp_gained.connect(_on_xp_gained)
	GameState.player_leveled_up.connect(_on_level_up)
	_refresh_player_panel()

func _refresh_player_panel() -> void:
	var lvl := GameState.player.level
	level_label.text = "Lv." + str(lvl)
	var xp_needed := GameState.xp_for_level(lvl + 1)
	xp_bar.max_value = xp_needed
	xp_bar.value = GameState.player.xp
	stamina_bar.value = GameState.player.stamina_ratio() * 100.0

func _on_score_changed(player_score: int, opp_score: int) -> void:
	score_label.text = str(player_score) + " - " + str(opp_score)

func _on_inning_started(inning: int, is_top: bool) -> void:
	var half := "Top" if is_top else "Bot"
	inning_label.text = half + " " + str(inning)
	count_label.text = "0-0"

func _on_out_recorded(outs: int) -> void:
	outs_label.text = str(outs) + " OUT" + ("S" if outs != 1 else "")

func _on_at_bat_started(_batter: PlayerData) -> void:
	if _game:
		count_label.text = str(_game.balls) + "-" + str(_game.strikes)

func _on_base_state_changed(runners: Array) -> void:
	pass

func _on_xp_gained(amount: int, total: int) -> void:
	show_notification("+" + str(amount) + " XP", Color(0.4, 0.9, 1.0))
	var lvl := GameState.player.level
	xp_bar.max_value = GameState.xp_for_level(lvl + 1)
	xp_bar.value = total

func _on_level_up(new_level: int) -> void:
	show_notification("LEVEL UP!  Lv." + str(new_level), Color(1.0, 0.85, 0.0))
	level_label.text = "Lv." + str(new_level)

func show_notification(text: String, color: Color = Color.WHITE) -> void:
	if notification_label == null:
		return
	if _notification_tween:
		_notification_tween.kill()
	notification_label.text = text
	notification_label.modulate = color
	notification_label.modulate.a = 1.0
	_notification_tween = create_tween()
	_notification_tween.tween_interval(1.5)
	_notification_tween.tween_property(notification_label, "modulate:a", 0.0, 0.5)
