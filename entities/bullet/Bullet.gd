extends Area2D

@export var speed: float = 650.0
@export var damage: float = 1.0

func _physics_process(delta: float) -> void:
	position.y -= speed * delta
	if not Game.PLAY_RECT.grow(10.0).has_point(global_position):
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.has_method("take_damage"):
		area.take_damage(damage)
		queue_free()
