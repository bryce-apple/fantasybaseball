extends Control

@onready var new_game_button: Button = $VBox/NewGameButton
@onready var continue_button: Button = $VBox/ContinueButton
@onready var settings_button: Button = $VBox/SettingsButton
@onready var quit_button: Button = $VBox/QuitButton
@onready var title_label: Label = $TitleLabel
@onready var version_label: Label = $VersionLabel
@onready var animated_bg: Node2D = $AnimatedBG if has_node("AnimatedBG") else null

const VERSION := "0.1.0"

func _ready() -> void:
	version_label.text = "v" + VERSION
	var has_save := FileAccess.file_exists(GameState.SAVE_PATH)
	continue_button.disabled = not has_save
	new_game_button.pressed.connect(_on_new_game)
	continue_button.pressed.connect(_on_continue)
	settings_button.pressed.connect(_on_settings)
	quit_button.pressed.connect(_on_quit)
	AudioManager.play_music("res://assets/audio/music/main_theme.ogg")
	_animate_title()

func _animate_title() -> void:
	if title_label == null:
		return
	var tween := create_tween().set_loops()
	tween.tween_property(title_label, "modulate", Color(1.0, 0.85, 0.2), 2.0)
	tween.tween_property(title_label, "modulate", Color(1.0, 1.0, 1.0), 2.0)

func _on_new_game() -> void:
	GameState._init_new_game()
	AudioManager.play_sfx("res://assets/audio/sfx/menu_confirm.ogg")
	_transition_to_overworld()

func _on_continue() -> void:
	if GameState.load_game():
		AudioManager.play_sfx("res://assets/audio/sfx/menu_confirm.ogg")
		_transition_to_overworld()

func _on_settings() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/settings.tscn")

func _on_quit() -> void:
	get_tree().quit()

func _transition_to_overworld() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.5)
	await tween.finished
	get_tree().change_scene_to_file("res://scenes/overworld/overworld.tscn")
