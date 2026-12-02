extends "res://entities/enemy1/enemy1.gd"
## Three-phase boss. Phase changes at 66% and 33% health, and enemy bullets are
## cleared on each change. `difficulty` (1-3) scales speed, rate and bullet counts.

signal phase_changed(phase)

@export var boss_name: String = "Boss"
@export var difficulty: int = 1

var phase := -1
var _pause := 0.0
var _timer_a := 0.0
var _timer_b := 0.0
var _timer_c := 0.0


func _ready() -> void:
	super()
	add_to_group("boss")
	stay_time = 0.0 # bosses never leave


# can't be hurt while flying in
func _can_be_hit() -> bool:
	return _state != "enter"


func _shoot(delta: float) -> void:
	var ratio := hp / max_hp
	var new_phase := 0
	if ratio <= 0.33:
		new_phase = 2
	elif ratio <= 0.66:
		new_phase = 1

	if new_phase != phase:
		phase = new_phase
		_timer_a = 0.0
		_timer_b = 0.5
		_timer_c = 1.0
		if phase > 0:
			_pause = 1.0 # short breather
			get_tree().call_group("enemy_bullet", "queue_free")
		phase_changed.emit(phase)

	if _pause > 0.0:
		_pause -= delta
		return

	var rate := 1.0 + 0.2 * (difficulty - 1)
	var spd := 1.0 + 0.12 * (difficulty - 1)
	_timer_a -= delta
	_timer_b -= delta
	_timer_c -= delta

	match phase:
		0:
			_spin += deg_to_rad(80.0) * delta
			if _timer_a <= 0.0:
				_timer_a += 0.2 / rate
				_spiral(4 + difficulty, _spin, 40.0, 190.0 * spd)
		1:
			_spin += deg_to_rad(-60.0) * delta
			if _timer_a <= 0.0:
				_timer_a += 0.28 / rate
				_spiral(3, _spin, 40.0, 180.0 * spd)
			if _timer_b <= 0.0:
				_timer_b += 1.1 / rate
				_fan(3 + difficulty, 16.0, 280.0 * spd)
		2:
			_spin += deg_to_rad(110.0) * delta
			if _timer_a <= 0.0:
				_timer_a += 0.14 / rate
				_spiral(2, _spin, 40.0, 230.0 * spd)
				_spiral(2, -_spin, 40.0, 200.0 * spd)
			if _timer_b <= 0.0:
				_timer_b += 1.6 / rate
				_spiral(12 + 2 * difficulty, _twist, 40.0, 170.0 * spd)
				_twist += 0.13
			if _timer_c <= 0.0:
				_timer_c += 1.4 / rate
				_fan(3, 14.0, 320.0 * spd)
