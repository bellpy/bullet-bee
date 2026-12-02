extends Area2D
## Generic enemy. Level data configures it through configure({...}).
## Patterns: "spiral" (rotating arms, your original enemy), "aimed" (fan at the player), "ring".

signal died(enemy)
signal health_changed(hp, max_hp)

const EnemyBullet := preload("res://entities/bullet/enemy_bullet.tscn")

@export var hp: float = 12.0
@export var points: int = 100
@export var pattern: String = "spiral"
@export var fire_interval: float = 0.25
@export var bullet_speed: float = 210.0
@export var arms: int = 4               # spiral: number of arms
@export var spin_speed: float = 100.0   # degrees per second
@export var spawn_radius: float = 70.0  # bullets appear this far from the centre
@export var count: int = 3              # aimed / ring: bullets per shot
@export var spread: float = 22.0        # aimed: degrees between bullets
@export var target_y: float = 170.0     # where it stops after flying in
@export var enter_speed: float = 200.0
@export var sway: float = 0.0           # horizontal sway amplitude (px)
@export var sway_speed: float = 1.0
@export var stay_time: float = 14.0     # seconds before it flies away (0 = never)
@export var tint: Color = Color(1, 1, 1)
@export var sprite_scale: float = 1.0

var max_hp: float
var _home_x: float
var _state := "enter"   # enter -> active -> leave
var _active_time := 0.0
var _fire_timer := 0.0
var _spin := 0.0
var _twist := 0.0
var _flash := 0.0
var _dead := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D


func configure(cfg: Dictionary) -> void:
	for key in cfg:
		set(key, cfg[key])


func _ready() -> void:
	add_to_group("enemy")
	max_hp = hp
	_home_x = position.x
	sprite.modulate = tint
	sprite.scale *= sprite_scale
	collision.scale *= sprite_scale


func _physics_process(delta: float) -> void:
	if _dead:
		return

	if _flash > 0.0:
		_flash -= delta
		sprite.self_modulate = Color(2, 2, 2) if _flash > 0.0 else Color(1, 1, 1)

	match _state:
		"enter":
			position.y = move_toward(position.y, target_y, enter_speed * delta)
			if is_equal_approx(position.y, target_y):
				_state = "active"
		"active":
			_active_time += delta
			position.x = _home_x + sin(_active_time * sway_speed) * sway
			_shoot(delta)
			if stay_time > 0.0 and _active_time >= stay_time:
				_state = "leave"
		"leave":
			position.y -= enter_speed * delta
			if position.y < Game.PLAY_RECT.position.y - 120.0:
				queue_free()


func _shoot(delta: float) -> void:
	_spin += deg_to_rad(spin_speed) * delta
	_fire_timer -= delta
	if _fire_timer <= 0.0:
		_fire_timer += fire_interval
		_fire()


func _fire() -> void:
	match pattern:
		"spiral":
			_spiral(arms, _spin, spawn_radius, bullet_speed)
		"aimed":
			_fan(count, spread, bullet_speed)
		"ring":
			_spiral(count, _spin + _twist, spawn_radius, bullet_speed)
			_twist += PI / count


# --- bullet patterns ---
func _spiral(n: int, base: float, radius: float, spd: float) -> void:
	for i in n:
		var a := base + TAU * i / n
		_spawn_bullet(global_position + Vector2.RIGHT.rotated(a) * radius, a, spd)

func _fan(n: int, spread_deg: float, spd: float) -> void:
	var base := _angle_to_player()
	for i in n:
		var off := deg_to_rad(spread_deg) * (i - (n - 1) / 2.0)
		_spawn_bullet(global_position, base + off, spd)

func _angle_to_player() -> float:
	var p = get_tree().get_first_node_in_group("player")
	if p == null:
		return PI / 2.0
	return global_position.angle_to_point(p.global_position)

func _spawn_bullet(pos: Vector2, angle: float, spd: float) -> void:
	var b = EnemyBullet.instantiate()
	b.speed = spd
	b.position = pos
	b.rotation = angle
	get_tree().current_scene.add_child(b)


# --- damage ---
func _can_be_hit() -> bool:
	return true

func take_damage(amount: float) -> void:
	if _dead or not _can_be_hit():
		return
	hp -= amount
	_flash = 0.05
	health_changed.emit(hp, max_hp)
	if hp <= 0.0:
		_die()

func _die() -> void:
	_dead = true
	remove_from_group("enemy")
	set_deferred("monitorable", false)
	Game.add_score(points)
	died.emit(self)
	var tw := create_tween().set_parallel()
	tw.tween_property(sprite, "modulate:a", 0.0, 0.2)
	tw.tween_property(sprite, "scale", sprite.scale * 1.4, 0.2)
	tw.chain().tween_callback(queue_free)
