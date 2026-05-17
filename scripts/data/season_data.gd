class_name SeasonData
extends Resource

enum GameResult { NOT_PLAYED, WIN, LOSS, TIE }

class ScheduledGame:
	var week: int
	var opponent: TeamData
	var stadium: String
	var result: GameResult = GameResult.NOT_PLAYED
	var player_score: int = 0
	var opponent_score: int = 0
	var mvp: PlayerData = null
	var xp_earned: int = 0

@export var season_number: int = 1
@export var current_week: int = 1
@export var total_weeks: int = 20
var games: Array[ScheduledGame] = []

func get_current_game() -> ScheduledGame:
	for g in games:
		if g.week == current_week and g.result == GameResult.NOT_PLAYED:
			return g
	return null

func get_remaining_games() -> Array[ScheduledGame]:
	var remaining: Array[ScheduledGame] = []
	for g in games:
		if g.result == GameResult.NOT_PLAYED:
			remaining.append(g)
	return remaining

func get_wins() -> int:
	var count := 0
	for g in games:
		if g.result == GameResult.WIN:
			count += 1
	return count

func get_losses() -> int:
	var count := 0
	for g in games:
		if g.result == GameResult.LOSS:
			count += 1
	return count

func advance_week() -> void:
	current_week += 1

func is_season_over() -> bool:
	return current_week > total_weeks or get_remaining_games().is_empty()

func record_result(game: ScheduledGame, player_score: int, opp_score: int) -> void:
	game.player_score = player_score
	game.opponent_score = opp_score
	if player_score > opp_score:
		game.result = GameResult.WIN
	elif opp_score > player_score:
		game.result = GameResult.LOSS
	else:
		game.result = GameResult.TIE

static func generate_season(team: TeamData, rivals: Array[TeamData], weeks: int) -> SeasonData:
	var season := SeasonData.new()
	season.total_weeks = weeks
	var stadiums := ["Thornwall Arena", "The Ember Coliseum", "Frostpeak Field",
					 "The Verdant Grounds", "Shadowmere Park", "The Iron Diamond"]
	for i in weeks:
		var game := ScheduledGame.new()
		game.week = i + 1
		game.opponent = rivals[i % rivals.size()]
		game.stadium = stadiums[randi() % stadiums.size()]
		season.games.append(game)
	return season
