extends Node

const MUSIC_VOLUME_KEY := "music_volume"
const SFX_VOLUME_KEY := "sfx_volume"

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_pool_size := 8
var _current_track: String = ""

var music_volume: float = 1.0 :
	set(v):
		music_volume = clampf(v, 0.0, 1.0)
		if _music_player:
			_music_player.volume_db = linear_to_db(music_volume)

var sfx_volume: float = 1.0

func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	add_child(_music_player)
	for i in _sfx_pool_size:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_players.append(p)
	_load_settings()

func play_music(track_path: String, loop: bool = true) -> void:
	if _current_track == track_path:
		return
	_current_track = track_path
	if ResourceLoader.exists(track_path):
		var stream: AudioStream = load(track_path)
		_music_player.stream = stream
		_music_player.play()
	else:
		push_warning("AudioManager: music track not found: " + track_path)

func stop_music() -> void:
	_music_player.stop()
	_current_track = ""

func fade_out_music(duration: float = 1.0) -> void:
	var tween := create_tween()
	tween.tween_property(_music_player, "volume_db", -80.0, duration)
	tween.tween_callback(stop_music)

func play_sfx(sfx_path: String) -> void:
	if not ResourceLoader.exists(sfx_path):
		push_warning("AudioManager: sfx not found: " + sfx_path)
		return
	var player := _get_free_sfx_player()
	if player == null:
		return
	player.stream = load(sfx_path)
	player.volume_db = linear_to_db(sfx_volume)
	player.play()

func _get_free_sfx_player() -> AudioStreamPlayer:
	for p in _sfx_players:
		if not p.playing:
			return p
	return _sfx_players[0]

func _load_settings() -> void:
	if not FileAccess.file_exists("user://settings.cfg"):
		return
	var cfg := ConfigFile.new()
	if cfg.load("user://settings.cfg") == OK:
		music_volume = cfg.get_value("audio", MUSIC_VOLUME_KEY, 1.0)
		sfx_volume = cfg.get_value("audio", SFX_VOLUME_KEY, 1.0)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", MUSIC_VOLUME_KEY, music_volume)
	cfg.set_value("audio", SFX_VOLUME_KEY, sfx_volume)
	cfg.save("user://settings.cfg")
