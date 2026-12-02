extends Area2D

var speed: float = 250.0

func _physics_process(delta: float) -> void:
	position += transform.x * speed * delta
	# free once it leaves the play area
	if not Game.PLAY_RECT.grow(40.0).has_point(position):
		queue_free()
