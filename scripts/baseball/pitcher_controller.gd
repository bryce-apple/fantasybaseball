class_name PitcherController
extends Node2D

signal pitch_thrown(pitch_data: PitchData)
signal power_meter_changed(value: float)
signal pitch_type_changed(type: PitchData.PitchType)
signal zone_selected(zone: Vector2i)

class PitchData:
	enum PitchType { FASTBALL, CURVEBALL, CHANGEUP, SLIDER, MAGIC_PITCH }
	var pitch_type: PitchType = PitchType.FASTBALL
	var zone: Vector2i = Vector2i(1, 1)
	var power: float = 1.0
	var accuracy: float = 1.0
	var magic_effect: String = ""
	var element: String = ""
	var speed: float = 0.0
	var curve_factor: float = 0.0

	func get_type_name() -> String:
		return PitchType.keys()[pitch_type]

const POWER_FILL_RATE := 2.0
const POWER_DECAY_RATE := 1.5
const OPTIMAL_POWER_MIN := 0.75
const OPTIMAL_POWER_MAX := 0.92

var pitcher: PlayerData = null
var is_player_controlled: bool = true
var active_ability: AbilityData = null

var _power: float = 0.0
var _filling: bool = false
var _current_pitch_type: PitchData.PitchType = PitchData.PitchType.FASTBALL
var _selected_zone: Vector2i = Vector2i(1, 1)
var _can_throw: bool = true
var _charge_tween: Tween = null

func _ready() -> void:
	set_process(false)

func setup(p: PlayerData, player_ctrl: bool) -> void:
	pitcher = p
	is_player_controlled = player_ctrl
	set_process(true)

func _process(delta: float) -> void:
	if not is_player_controlled or not _can_throw:
		return
	if Input.is_action_just_pressed("pitch"):
		_start_charge()
	elif Input.is_action_just_released("pitch"):
		_release_pitch()
	if _filling:
		_power = min(1.0, _power + POWER_FILL_RATE * delta)
		emit_signal("power_meter_changed", _power)
		if _power >= 1.0:
			_release_pitch()

func _start_charge() -> void:
	if not _can_throw:
		return
	_filling = true
	_power = 0.0
	AudioManager.play_sfx("res://assets/audio/sfx/pitch_charge.ogg")

func _release_pitch() -> void:
	if not _filling:
		return
	_filling = false
	_throw_pitch(_power, _current_pitch_type, _selected_zone)

func throw_ai_pitch() -> void:
	if pitcher == null:
		return
	await get_tree().create_timer(randf_range(0.8, 1.5)).timeout
	var power := randf_range(0.6, 1.0)
	var type := _choose_ai_pitch_type()
	var zone := Vector2i(randi() % 3, randi() % 3)
	_throw_pitch(power, type, zone)

func _choose_ai_pitch_type() -> PitchData.PitchType:
	var magic := pitcher.get_magic_power() if pitcher else 5.0
	var roll := randf() * 100.0
	if magic > 15.0 and roll < 20.0:
		return PitchData.PitchType.MAGIC_PITCH
	elif roll < 45.0:
		return PitchData.PitchType.FASTBALL
	elif roll < 65.0:
		return PitchData.PitchType.CURVEBALL
	elif roll < 80.0:
		return PitchData.PitchType.CHANGEUP
	else:
		return PitchData.PitchType.SLIDER

func _throw_pitch(power: float, type: PitchData.PitchType, zone: Vector2i) -> void:
	_can_throw = false
	var pitch := PitchData.new()
	pitch.pitch_type = type
	pitch.zone = zone
	pitch.power = power
	pitch.accuracy = _calculate_accuracy(power)
	pitch.speed = _calculate_speed(power, type)
	pitch.curve_factor = _calculate_curve(type)
	if active_ability != null:
		_apply_ability_to_pitch(pitch, active_ability)
		active_ability = null
	emit_signal("pitch_thrown", pitch)
	AudioManager.play_sfx("res://assets/audio/sfx/pitch_throw.ogg")

func _calculate_accuracy(power: float) -> float:
	var agility := pitcher.get_fielding_range() if pitcher else 10.0
	var optimal := 1.0 if (power >= OPTIMAL_POWER_MIN and power <= OPTIMAL_POWER_MAX) else 0.0
	var base_acc := clampf((agility / 20.0) + optimal * 0.3, 0.1, 1.0)
	return base_acc

func _calculate_speed(power: float, type: PitchData.PitchType) -> float:
	var base_speed := (pitcher.get_pitch_speed() if pitcher else 10.0) * power
	match type:
		PitchData.PitchType.FASTBALL: return base_speed * 1.2
		PitchData.PitchType.CURVEBALL: return base_speed * 0.85
		PitchData.PitchType.CHANGEUP: return base_speed * 0.65
		PitchData.PitchType.SLIDER: return base_speed * 0.95
		PitchData.PitchType.MAGIC_PITCH: return base_speed * 1.1
		_: return base_speed

func _calculate_curve(type: PitchData.PitchType) -> float:
	match type:
		PitchData.PitchType.FASTBALL: return 0.1
		PitchData.PitchType.CURVEBALL: return 1.0
		PitchData.PitchType.CHANGEUP: return 0.3
		PitchData.PitchType.SLIDER: return 0.7
		PitchData.PitchType.MAGIC_PITCH: return randf_range(0.5, 2.0)
		_: return 0.0

func _apply_ability_to_pitch(pitch: PitchData, ability: AbilityData) -> void:
	var speed_mult: float = ability.get_effect("speed_multiplier", 1.0)
	var curve_bonus: float = ability.get_effect("curve_factor", 0.0)
	var element: String = ability.get_effect("magic_element", "")
	pitch.speed *= speed_mult
	pitch.curve_factor += curve_bonus
	pitch.magic_effect = ability.ability_id
	pitch.element = element

func select_pitch_type(type: PitchData.PitchType) -> void:
	_current_pitch_type = type
	emit_signal("pitch_type_changed", type)

func select_zone(zone: Vector2i) -> void:
	_selected_zone = zone
	emit_signal("zone_selected", zone)

func activate_ability(ability: AbilityData) -> bool:
	if ability == null or not ability.is_ready():
		return false
	active_ability = ability
	ability.use()
	return true

func reset_for_next_pitch() -> void:
	_can_throw = true
	_power = 0.0
	emit_signal("power_meter_changed", 0.0)
