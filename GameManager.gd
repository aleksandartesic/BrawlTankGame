extends Node

enum Difficulty {EASY, MEDIUM, HARD}
var current_difficulty = Difficulty.EASY

# Panzer-Anzahl pro Schwierigkeitsgrad
var enemy_tank_count = {
	Difficulty.EASY: 2,
	Difficulty.MEDIUM: 4, 
	Difficulty.HARD: 6
}

# Gegner-Lebenspunkte pro Schwierigkeitsgrad
var enemy_health = {
	Difficulty.EASY: 100,
	Difficulty.MEDIUM: 150,
	Difficulty.HARD: 200
}

func set_difficulty_from_string(diff_string: String):
	match diff_string:
		"easy": current_difficulty = Difficulty.EASY
		"medium": current_difficulty = Difficulty.MEDIUM
		"hard": current_difficulty = Difficulty.HARD

func get_enemy_count() -> int:
	return enemy_tank_count[current_difficulty]

func get_enemy_health() -> int:
	return enemy_health[current_difficulty]
