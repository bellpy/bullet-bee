extends CharacterBody2D

@export var speed: float = 450.0
@export var fireDelay: float = 0.1
@export var invulnerable_time: float = 2.0

var plBullet := preload("res://entities/bullet/bullet.tscn")

var _invulnerable := 0.0
var _alive := true

@onready var firing_position = $FiringPosition
@onready var fireDelayTimer = $FireDelayTimer
@onready var hurtbox: Area2D = $Hurtbox
@onready var sprite: Sprite2D = $Sprite2D

func shoot_bullet() -> void:
	fireDelayTimer.start(fireDelay)
	var bullet = plBullet.instantiate()
	bullet.global_position = firing_position.global_position
	get_tree().current_scene.add_child(bullet)

func _physics_process(delta: float) -> void:
	if not _alive:
		return

	# move_and_slide() with a real velocity so the boundary walls actually work
	velocity = Input.get_vector("left", "right", "up", "down") * speed
	move_and_slide()

	if Input.is_action_pressed("shoot_bullet") and fireDelayTimer.is_stopped():
		shoot_bullet()

	if _invulnerable > 0.0:
		_invulnerable -= delta
		# blink while invulnerable
		sprite.modulate.a = 0.35 if int(_invulnerable * 12.0) % 2 == 0 else 1.0
		if _invulnerable <= 0.0:
			sprite.modulate.a = 1.0
	else:
		for area in hurtbox.get_overlapping_areas():
			if area.is_in_group("enemy_bullet"):
				area.queue_free()
				_hurt()
				break
			elif area.is_in_group("enemy"):
				_hurt()
				break

func _hurt() -> void:
	Game.hurt()
	if Game.lives <= 0:
		_alive = false
		hide()
		hurtbox.set_deferred("monitoring", false)
	else:
		_invulnerable = invulnerable_time
