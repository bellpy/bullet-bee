extends CharacterBody2D

var vel = Vector2(0,0)
var speed: float = 450 
var plBullet := preload(("res://entities/bullet/bullet.tscn"))

@export var fireDelay: float = 0.1

@onready var firing_position = $FiringPosition
@onready var fireDelayTimer = $FireDelayTimer

func shoot_bullet():
	fireDelayTimer.start(fireDelay)
	var bullet = plBullet.instantiate()
	bullet.global_position = firing_position.global_position
	get_tree().current_scene.add_child(bullet)

func _physics_process(delta):
	var dirVec := Vector2(0,0)
	if Input.get_action_strength("left"):
		dirVec.x -= 1
	if Input.get_action_strength("right"):
		dirVec.x += 1	
	if Input.get_action_strength("up"):
		dirVec.y -= 1
	if Input.get_action_strength("down"):
		dirVec.y += 1
	if Input.is_action_pressed("shoot_bullet") and fireDelayTimer.is_stopped():
		shoot_bullet()
	move_and_slide()

	vel = dirVec.normalized() * speed
	position += vel * delta
