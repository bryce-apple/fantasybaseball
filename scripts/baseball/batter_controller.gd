class_name BatterController
extends Node2D

signal swing_attempted(timing_quality: float, direction: Vector2, is_perfect: bool)
signal ability_activated(ability: AbilityData)
signal swing_missed
signal foul_ball
signal hit_result(outcome: BaseballGame.AtBatResult.Outcome, is_perfect: bool, magic_effect: String)

const PERFECT_WINDOW := 0.08
const GOOD_WINDOW := 0.18
const CONTACT_WINDOW := 0.30

var batter: PlayerData = null
var is_player_controlled: bool = true
var current_pitch: PitcherController.PitchData = null
var active_ability: AbilityData = null

var _can_swing: bool = false
var _swing_direction: Vector2 = Vector2.ZERO
var _pending_ability: AbilityData = null
var _timing_reference: float = 0.0

func setup(b: PlayerData, player_ctrl: bool) -> void:
	batter = b
	is_player_controlled = player_ctrl

func receive_pitch(pitch: PitcherController.PitchData) -> void:
	current_pitch = pitch
	_can_swing = true
	_timing_reference = Time.get_ticks_msec() / 1000.0

func _input(event: InputEvent) -> void:
	if not is_player_controlled or not _can_swing:
		return
	if event.is_action_pressed("swing"):
		_attempt_swing()
	if event.is_action_pressed("ability_1") and batter:
		_try_activate_ability(0)
	if event.is_action_pressed("ability_2") and batter:
		_try_activate_ability(1)
	var dir := Vector2.ZERO
	if Input.is_action_pressed("move_left"): dir.x = -1.0
	elif Input.is_action_pressed("move_right"): dir.x = 1.0
	if Input.is_action_pressed("move_up"): dir.y = -1.0
	elif Input.is_action_pressed("move_down"): dir.y = 1.0
	if dir != Vector2.ZERO:
		_swing_direction = dir.normalized()

func _attempt_swing() -> void:
	if not _can_swing:
		return
	_can_swing = false
	var elapsed := (Time.get_ticks_msec() / 1000.0) - _timing_reference
	var timing_quality := _evaluate_timing(elapsed)
	var is_perfect := timing_quality >= 1.0 - PERFECT_WINDOW

	if _pending_ability != null:
		_apply_ability_modifiers(_pending_ability, timing_quality)

	var outcome := _calculate_hit_outcome(timing_quality)
	emit_signal("swing_attempted", timing_quality, _swing_direction, is_perfect)

	match outcome:
		BaseballGame.AtBatResult.Outcome.STRIKEOUT:
			emit_signal("swing_missed")
		_:
			var magic_str := _pending_ability.ability_id if _pending_ability else ""
			emit_signal("hit_result", outcome, is_perfect, magic_str)

	_pending_ability = null

func _evaluate_timing(elapsed: float) -> float:
	if current_pitch == null:
		return 0.0
	var ideal_time := _get_ideal_swing_time()
	var diff := abs(elapsed - ideal_time)
	var agility := batter.get_fielding_range() if batter else 10.0
	var window := CONTACT_WINDOW - (agility * 0.003)
	window = clampf(window, 0.15, CONTACT_WINDOW)
	if diff > window:
		return 0.0
	return 1.0 - (diff / window)

func _get_ideal_swing_time() -> float:
	if current_pitch == null:
		return 0.5
	var base_time := 60.0 / current_pitch.speed
	return clampf(base_time, 0.25, 0.8)

func _calculate_hit_outcome(timing: float) -> BaseballGame.AtBatResult.Outcome:
	if timing <= 0.0:
		return BaseballGame.AtBatResult.Outcome.STRIKEOUT

	var power := batter.get_batting_power() if batter else 10.0
	var luck := batter.get_luck() if batter else 5.0
	var roll := randf() * 100.0 + luck * 0.3

	if timing >= 1.0 - PERFECT_WINDOW:
		if power > 20.0 or roll > 85.0:
			return BaseballGame.AtBatResult.Outcome.HOME_RUN
		elif roll > 65.0:
			return BaseballGame.AtBatResult.Outcome.TRIPLE
		else:
			return BaseballGame.AtBatResult.Outcome.DOUBLE
	elif timing >= 1.0 - GOOD_WINDOW:
		if roll > 80.0:
			return BaseballGame.AtBatResult.Outcome.TRIPLE
		elif roll > 50.0:
			return BaseballGame.AtBatResult.Outcome.DOUBLE
		else:
			return BaseballGame.AtBatResult.Outcome.SINGLE
	else:
		if roll > 60.0:
			return BaseballGame.AtBatResult.Outcome.SINGLE
		elif roll > 35.0:
			return BaseballGame.AtBatResult.Outcome.FIELDERS_CHOICE
		else:
			return BaseballGame.AtBatResult.Outcome.STRIKEOUT

func _apply_ability_modifiers(ability: AbilityData, timing: float) -> void:
	if ability.ability_id == "power_swing":
		pass
	elif ability.ability_id == "thunder_smash":
		var thunder: bool = ability.get_effect("guaranteed_hr_on_perfect", false)
		if thunder and timing >= 1.0 - PERFECT_WINDOW:
			emit_signal("hit_result", BaseballGame.AtBatResult.Outcome.HOME_RUN, true, "thunder_smash")
			_pending_ability = null

func _try_activate_ability(slot: int) -> void:
	if batter == null:
		return
	var batting_abilities: Array[AbilityData] = []
	for ab in batter.abilities:
		if ab.ability_type == AbilityData.AbilityType.ACTIVE_BATTING:
			batting_abilities.append(ab)
	if slot < batting_abilities.size():
		var ability: AbilityData = batting_abilities[slot]
		if ability.is_ready():
			_pending_ability = ability
			ability.use()
			emit_signal("ability_activated", ability)

func simulate_ai_swing(pitch: PitcherController.PitchData) -> void:
	current_pitch = pitch
	if batter == null:
		return
	await get_tree().create_timer(randf_range(0.1, 0.4)).timeout
	var agility := batter.get_fielding_range()
	var timing := randf_range(0.3, 0.9) * (agility / 20.0)
	var outcome := _calculate_hit_outcome(timing)
	emit_signal("swing_attempted", timing, Vector2.RIGHT, false)
	if outcome == BaseballGame.AtBatResult.Outcome.STRIKEOUT:
		emit_signal("swing_missed")
	else:
		emit_signal("hit_result", outcome, false, "")
