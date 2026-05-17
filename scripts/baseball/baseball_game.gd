class_name BaseballGame
extends Node

signal inning_started(inning: int, is_top: bool)
signal inning_ended(inning: int, is_top: bool)
signal at_bat_started(batter: PlayerData)
signal at_bat_ended(result: AtBatResult)
signal score_changed(player_score: int, opponent_score: int)
signal game_over(player_score: int, opponent_score: int, won: bool)
signal out_recorded(outs: int)
signal run_scored(team: String, runs_scored: int)
signal base_state_changed(runners: Array)

enum PlayState {
	PRE_GAME,
	PITCHING,
	BATTING,
	FIELDING,
	BASE_RUNNING,
	BETWEEN_PLAYS,
	INNING_BREAK,
	GAME_OVER,
}

class AtBatResult:
	enum Outcome { STRIKEOUT, WALK, SINGLE, DOUBLE, TRIPLE, HOME_RUN, SACRIFICE_FLY, FIELDERS_CHOICE, ERROR }
	var outcome: Outcome
	var batter: PlayerData
	var runs_batted_in: int = 0
	var is_perfect_hit: bool = false
	var magic_effect: String = ""
	var xp_earned: int = 0

	func get_outcome_name() -> String:
		return Outcome.keys()[outcome]

class BaseState:
	var first: PlayerData = null
	var second: PlayerData = null
	var third: PlayerData = null

	func is_empty() -> bool:
		return first == null and second == null and third == null

	func runner_count() -> int:
		var count := 0
		if first: count += 1
		if second: count += 1
		if third: count += 1
		return count

	func advance_all(bases: int) -> int:
		var runs := 0
		if third:
			runs += 1
			third = null
		if second:
			if bases >= 2:
				runs += 1
				second = null
			elif bases == 1:
				third = second
				second = null
		if first:
			if bases >= 3:
				runs += 1
				first = null
			elif bases == 2:
				third = first
				first = null
			elif bases == 1:
				second = first
				first = null
		return runs

const TOTAL_INNINGS := 9
const OUTS_PER_INNING := 3

var state: PlayState = PlayState.PRE_GAME
var current_inning: int = 1
var is_top_inning: bool = true
var outs: int = 0
var balls: int = 0
var strikes: int = 0
var player_score: int = 0
var opponent_score: int = 0
var bases := BaseState.new()

var player_team: TeamData
var opponent_team: TeamData
var player_lineup_index: int = 0
var opponent_lineup_index: int = 0
var at_bat_result: AtBatResult = null

var pitcher_controller: Node = null
var batter_controller: Node = null

func setup(player_tm: TeamData, opponent_tm: TeamData) -> void:
	player_team = player_tm
	opponent_team = opponent_tm
	_reset_game()

func _reset_game() -> void:
	current_inning = 1
	is_top_inning = true
	outs = 0
	balls = 0
	strikes = 0
	player_score = 0
	opponent_score = 0
	bases = BaseState.new()
	player_lineup_index = 0
	opponent_lineup_index = 0

func start_game() -> void:
	state = PlayState.PITCHING
	emit_signal("inning_started", current_inning, is_top_inning)
	_begin_at_bat()

func _begin_at_bat() -> void:
	balls = 0
	strikes = 0
	var batter := _get_current_batter()
	emit_signal("at_bat_started", batter)
	if is_top_inning:
		state = PlayState.PITCHING
	else:
		state = PlayState.BATTING

func _get_current_batter() -> PlayerData:
	if is_top_inning:
		var lineup := opponent_team.get_lineup()
		return lineup[opponent_lineup_index % lineup.size()]
	else:
		var lineup := player_team.get_lineup()
		return lineup[player_lineup_index % lineup.size()]

func _get_current_pitcher() -> PlayerData:
	if is_top_inning:
		return player_team.get_pitcher()
	else:
		return opponent_team.get_pitcher()

func record_strike(is_swinging: bool = false) -> void:
	strikes += 1
	if strikes >= 3:
		_record_out(AtBatResult.Outcome.STRIKEOUT)
	else:
		emit_signal("at_bat_started", _get_current_batter())

func record_ball() -> void:
	balls += 1
	if balls >= 4:
		_record_walk()
	else:
		emit_signal("at_bat_started", _get_current_batter())

func record_hit(outcome: AtBatResult.Outcome, is_perfect: bool = false, magic_effect: String = "") -> void:
	var result := AtBatResult.new()
	result.outcome = outcome
	result.batter = _get_current_batter()
	result.is_perfect_hit = is_perfect
	result.magic_effect = magic_effect

	var bases_advanced := _outcome_to_bases(outcome)
	var runs := bases.advance_all(bases_advanced)

	match outcome:
		AtBatResult.Outcome.SINGLE: bases.first = result.batter
		AtBatResult.Outcome.DOUBLE: bases.second = result.batter
		AtBatResult.Outcome.TRIPLE: bases.third = result.batter
		AtBatResult.Outcome.HOME_RUN:
			runs += 1

	result.runs_batted_in = runs
	result.xp_earned = _calculate_hit_xp(outcome, runs, is_perfect)

	_add_score(runs)
	emit_signal("base_state_changed", _get_base_array())
	emit_signal("run_scored", _current_batting_team_name(), runs)
	_finalize_at_bat(result)

func _outcome_to_bases(outcome: AtBatResult.Outcome) -> int:
	match outcome:
		AtBatResult.Outcome.SINGLE: return 1
		AtBatResult.Outcome.DOUBLE: return 2
		AtBatResult.Outcome.TRIPLE: return 3
		AtBatResult.Outcome.HOME_RUN: return 4
		_: return 0

func _record_out(outcome: AtBatResult.Outcome) -> void:
	var result := AtBatResult.new()
	result.outcome = outcome
	result.batter = _get_current_batter()
	result.xp_earned = _calculate_out_xp(outcome)
	outs += 1
	emit_signal("out_recorded", outs)
	_finalize_at_bat(result)

func _record_walk() -> void:
	var result := AtBatResult.new()
	result.outcome = AtBatResult.Outcome.WALK
	result.batter = _get_current_batter()
	var pushed_run := false
	if bases.third and bases.second and bases.first:
		pushed_run = true
		_add_score(1)
	bases.advance_all(1)
	bases.first = result.batter
	if pushed_run:
		result.runs_batted_in = 1
	_finalize_at_bat(result)

func _finalize_at_bat(result: AtBatResult) -> void:
	at_bat_result = result
	if not is_top_inning and result.xp_earned > 0:
		GameState.gain_xp(result.xp_earned)
	emit_signal("at_bat_ended", result)
	_advance_lineup()
	if outs >= OUTS_PER_INNING:
		_end_half_inning()
	else:
		state = PlayState.BETWEEN_PLAYS

func _advance_lineup() -> void:
	if is_top_inning:
		opponent_lineup_index += 1
	else:
		player_lineup_index += 1

func _end_half_inning() -> void:
	outs = 0
	balls = 0
	strikes = 0
	bases = BaseState.new()
	emit_signal("inning_ended", current_inning, is_top_inning)
	emit_signal("base_state_changed", _get_base_array())
	if is_top_inning:
		is_top_inning = false
		emit_signal("inning_started", current_inning, is_top_inning)
		state = PlayState.INNING_BREAK
	else:
		current_inning += 1
		if current_inning > TOTAL_INNINGS:
			_check_game_over()
		else:
			is_top_inning = true
			emit_signal("inning_started", current_inning, is_top_inning)
			state = PlayState.INNING_BREAK

func _check_game_over() -> void:
	if current_inning > TOTAL_INNINGS and player_score != opponent_score:
		_end_game()
	elif current_inning > TOTAL_INNINGS + 3:
		_end_game()

func _end_game() -> void:
	state = PlayState.GAME_OVER
	var won := player_score > opponent_score
	if won:
		player_team.wins += 1
		GameState.gain_xp(200)
	else:
		player_team.losses += 1
		GameState.gain_xp(50)
	emit_signal("game_over", player_score, opponent_score, won)

func begin_next_play() -> void:
	if state == PlayState.BETWEEN_PLAYS or state == PlayState.INNING_BREAK:
		_begin_at_bat()

func simulate_opponent_at_bat() -> void:
	var batter := _get_current_batter()
	var pitcher := _get_current_pitcher()
	var outcome := _simulate_at_bat_outcome(batter, pitcher)
	match outcome:
		AtBatResult.Outcome.STRIKEOUT, AtBatResult.Outcome.FIELDERS_CHOICE:
			_record_out(outcome)
		AtBatResult.Outcome.WALK:
			balls = 4
			_record_walk()
		_:
			record_hit(outcome)

func _simulate_at_bat_outcome(batter: PlayerData, pitcher: PlayerData) -> AtBatResult.Outcome:
	var batter_power := batter.get_batting_power()
	var pitch_speed := pitcher.get_pitch_speed()
	var luck := batter.get_luck()
	var roll := randf() * 100.0 + luck * 0.5
	var difficulty := pitch_speed * 0.5
	if roll < 15.0 + difficulty * 0.3:
		return AtBatResult.Outcome.STRIKEOUT
	elif roll < 25.0:
		return AtBatResult.Outcome.WALK
	elif roll < 55.0:
		return AtBatResult.Outcome.SINGLE
	elif roll < 72.0:
		return AtBatResult.Outcome.DOUBLE
	elif roll < 83.0:
		return AtBatResult.Outcome.TRIPLE
	elif roll < 90.0 + batter_power * 0.1:
		return AtBatResult.Outcome.HOME_RUN
	else:
		return AtBatResult.Outcome.FIELDERS_CHOICE

func _add_score(runs: int) -> void:
	if is_top_inning:
		opponent_score += runs
	else:
		player_score += runs
	emit_signal("score_changed", player_score, opponent_score)

func _current_batting_team_name() -> String:
	return opponent_team.team_name if is_top_inning else player_team.team_name

func _get_base_array() -> Array:
	return [bases.first, bases.second, bases.third]

func _calculate_hit_xp(outcome: AtBatResult.Outcome, runs: int, perfect: bool) -> int:
	var base_xp := 0
	match outcome:
		AtBatResult.Outcome.SINGLE: base_xp = 15
		AtBatResult.Outcome.DOUBLE: base_xp = 25
		AtBatResult.Outcome.TRIPLE: base_xp = 40
		AtBatResult.Outcome.HOME_RUN: base_xp = 60
		AtBatResult.Outcome.WALK: base_xp = 5
	base_xp += runs * 10
	if perfect:
		base_xp = int(base_xp * 1.5)
	return base_xp

func _calculate_out_xp(outcome: AtBatResult.Outcome) -> int:
	if is_top_inning:
		match outcome:
			AtBatResult.Outcome.STRIKEOUT: return 20
			_: return 5
	return 0
