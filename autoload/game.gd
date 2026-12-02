extends Node
## Global game state
signal lives_changed(lives: int)
signal score_changed(score: int)
signal game_over

const MAX_LIVES := 4
const FINAL_LEVEL := 3
# The playable area inside frame/boundary walls.
const PLAY_RECT := Rect2(35, 36, 793, 650)
const LEVEL_PATHS := {
	1: "res://scenes/level1.tscn",
	2: "res://scenes/level2.tscn",
	3: "res://scenes/level3.tscn",
}

var lives := MAX_LIVES
var score := 0
var level := 1
var checkpoint_score := 0 # score at the start of the current level (used on retry)

func new_run() -> void:
	lives = MAX_LIVES
	score = 0
	level = 1
	checkpoint_score = 0
	lives_changed.emit(lives)
	score_changed.emit(score)

func retry_level() -> void:
	lives = MAX_LIVES
	score = checkpoint_score
	lives_changed.emit(lives)
	score_changed.emit(score)

func add_score(amount: int) -> void:
	score += amount
	score_changed.emit(score)

func hurt() -> void:
	if lives <= 0:
		return
	lives -= 1
	lives_changed.emit(lives)
	if lives == 0:
		game_over.emit()

func level_path(n: int) -> String:
	return LEVEL_PATHS[n]
