extends Node2D
## One script drives all three levels. Set `level_number` per scene
## (level1.tscn = 1, level2.tscn / level3.tscn inherit level1.tscn).
## Edit TYPES and LEVELS below to change enemies, timing and bosses.

@export var level_number: int = 1

const EnemyScene := preload("res://entities/enemy1/enemy1.tscn")
const BossScene := preload("res://entities/boss/boss.tscn")
const OverlayScript := preload("res://scenes/overlay.gd")

const BG_TINTS := [Color(1, 1, 1), Color(0.85, 0.8, 1.0), Color(1.0, 0.8, 0.8)]

# Enemy presets
var TYPES := {
	"spinner": {"pattern": "spiral", "hp": 12.0, "arms": 4, "spin_speed": 100.0,
		"fire_interval": 0.25, "bullet_speed": 210.0, "spawn_radius": 70.0, "points": 100},
	"shooter": {"pattern": "aimed", "hp": 8.0, "count": 3, "spread": 22.0,
		"fire_interval": 1.2, "bullet_speed": 280.0, "points": 150,
		"sway": 120.0, "sway_speed": 0.9, "tint": Color(0.75, 1.0, 0.75)},
	"ringer": {"pattern": "ring", "hp": 18.0, "count": 14, "spin_speed": 0.0,
		"fire_interval": 1.5, "bullet_speed": 180.0, "spawn_radius": 40.0, "points": 200,
		"tint": Color(0.8, 0.8, 1.0)},
}

# Waves: "t" = seconds after level start. Enemy = [type, x, stop_y, optional overrides].
# Playfield is x 36..828. The boss appears once all waves are spawned and cleared.
var LEVELS := {
	1: {
		"waves": [
			{"t": 1.0, "enemies": [["spinner", 432, 170]]},
			{"t": 14.0, "enemies": [["shooter", 230, 150], ["shooter", 630, 150]]},
			{"t": 28.0, "enemies": [["spinner", 250, 200, {"spin_speed": -90.0}], ["spinner", 610, 200]]},
			{"t": 42.0, "enemies": [["shooter", 140, 140], ["shooter", 432, 200], ["shooter", 720, 140]]},
		],
		"boss": {"boss_name": "Wailiam Sobert", "hp": 200.0, "difficulty": 1, "points": 2000,
			"tint": Color(1.0, 1.0, 1.0)},
	},
	2: {
		"waves": [
			{"t": 1.0, "enemies": [["shooter", 200, 140], ["shooter", 660, 140]]},
			{"t": 10.0, "enemies": [["ringer", 432, 190]]},
			{"t": 24.0, "enemies": [["spinner", 230, 170, {"spin_speed": -120.0}], ["spinner", 640, 170, {"spin_speed": 120.0}]]},
			{"t": 38.0, "enemies": [["ringer", 260, 160], ["ringer", 600, 160], ["shooter", 432, 260]]},
		],
		"boss": {"boss_name": "Hootsifer", "hp": 320.0, "difficulty": 2, "points": 3000,
			"tint": Color(1.0, 0.75, 0.5)},
	},
	3: {
		"waves": [
			{"t": 1.0, "enemies": [["shooter", 150, 140], ["shooter", 432, 120], ["shooter", 710, 140]]},
			{"t": 10.0, "enemies": [["spinner", 250, 180, {"arms": 5, "spin_speed": 130.0}], ["ringer", 620, 170]]},
			{"t": 24.0, "enemies": [["shooter", 120, 130], ["shooter", 290, 130], ["shooter", 570, 130], ["shooter", 740, 130], ["ringer", 432, 220]]},
			{"t": 38.0, "enemies": [["ringer", 230, 170], ["ringer", 630, 170], ["spinner", 432, 260, {"arms": 6, "spin_speed": -140.0, "fire_interval": 0.3}]]},
		],
		"boss": {"boss_name": "Influenza Jones", "hp": 480.0, "difficulty": 3, "points": 5000,
			"tint": Color(1.0, 0.55, 0.55)},
	},
}

var _time := 0.0
var _wave_index := 0
var _boss_spawned := false
var _ended := false
var _overlay
var _boss_bar: ProgressBar
var _boss_label: Label

@onready var hearts := $Hearts.get_children()
@onready var info_label: RichTextLabel = $RichTextLabel

func _ready() -> void:
	Game.level = level_number
	Game.checkpoint_score = Game.score
	$Background.modulate = BG_TINTS[level_number - 1]

	_overlay = OverlayScript.new()
	add_child(_overlay)
	_build_boss_ui()

	Game.lives_changed.connect(_update_hud.unbind(1))
	Game.score_changed.connect(_update_hud.unbind(1))
	Game.game_over.connect(_on_game_over)
	_update_hud()

	_overlay.banner("LEVEL %d" % level_number)

func _build_boss_ui() -> void:
	_boss_label = Label.new()
	_boss_label.position = Vector2(881, 505)
	_boss_label.size = Vector2(217, 24)
	_boss_label.visible = false
	add_child(_boss_label)
	_boss_bar = ProgressBar.new()
	_boss_bar.position = Vector2(881, 535)
	_boss_bar.size = Vector2(217, 20)
	_boss_bar.show_percentage = false
	_boss_bar.visible = false
	add_child(_boss_bar)

func _update_hud() -> void:
	for i in hearts.size():
		hearts[i].visible = i < Game.lives
	info_label.text = "Score: %d\n\nLevel: %d" % [Game.score, level_number]

func _physics_process(delta: float) -> void:
	if _ended:
		return
	_time += delta

	var waves: Array = LEVELS[level_number]["waves"]
	while _wave_index < waves.size() and _time >= waves[_wave_index]["t"]:
		_spawn_wave(waves[_wave_index])
		_wave_index += 1

	if _wave_index >= waves.size() and not _boss_spawned \
			and get_tree().get_nodes_in_group("enemy").is_empty():
		_spawn_boss()

func _spawn_wave(wave: Dictionary) -> void:
	for e in wave["enemies"]:
		var cfg: Dictionary = TYPES[e[0]].duplicate()
		if e.size() > 3:
			cfg.merge(e[3], true)
		cfg["target_y"] = e[2]
		var enemy = EnemyScene.instantiate()
		enemy.configure(cfg)
		enemy.position = Vector2(e[1], Game.PLAY_RECT.position.y - 60.0)
		add_child(enemy)

func _spawn_boss() -> void:
	_boss_spawned = true
	var cfg: Dictionary = LEVELS[level_number]["boss"].duplicate()
	cfg["sprite_scale"] = 2.0
	cfg["target_y"] = 150.0
	cfg["enter_speed"] = 120.0
	cfg["sway"] = 260.0
	cfg["sway_speed"] = 0.5

	var boss = BossScene.instantiate()
	boss.configure(cfg)
	boss.position = Vector2(Game.PLAY_RECT.get_center().x, Game.PLAY_RECT.position.y - 140.0)
	boss.health_changed.connect(_on_boss_health)
	boss.died.connect(_on_boss_died)
	add_child(boss)

	_boss_bar.max_value = cfg["hp"]
	_boss_bar.value = cfg["hp"]
	_boss_bar.visible = true
	_boss_label.text = cfg["boss_name"]
	_boss_label.visible = true
	_overlay.banner("WARNING!\n%s" % cfg["boss_name"], 2.5)

func _on_boss_health(hp: float, _max_hp: float) -> void:
	_boss_bar.value = hp

func _on_boss_died(_boss) -> void:
	_ended = true
	get_tree().call_group("enemy_bullet", "queue_free")
	_boss_bar.visible = false
	_boss_label.visible = false
	await get_tree().create_timer(1.5).timeout
	get_tree().paused = true

	if level_number < Game.FINAL_LEVEL:
		_overlay.prompt("LEVEL %d CLEAR!" % level_number, "Press Enter to continue")
		await _overlay.confirmed
		get_tree().paused = false
		Game.level = level_number + 1
		get_tree().change_scene_to_file(Game.level_path(Game.level))
	else:
		_overlay.prompt("YOU WIN!", "Final score: %d\nPress Enter to play again" % Game.score)
		await _overlay.confirmed
		get_tree().paused = false
		Game.new_run()
		get_tree().change_scene_to_file(Game.level_path(1))

func _on_game_over() -> void:
	if _ended:
		return
	_ended = true
	await get_tree().create_timer(0.8).timeout
	get_tree().paused = true
	_overlay.prompt("GAME OVER", "Press Enter to retry level %d" % level_number)
	await _overlay.confirmed
	get_tree().paused = false
	Game.retry_level()
	get_tree().reload_current_scene()
