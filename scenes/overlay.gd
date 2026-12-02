extends CanvasLayer
## Banners ("LEVEL 1", "WARNING") and pause prompts ("GAME OVER", "LEVEL CLEAR").
## Built entirely in code so there are no extra scenes to wire up.

signal confirmed

var _dim := ColorRect.new()
var _banner := Label.new()
var _title := Label.new()
var _sub := Label.new()
var _waiting := false


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # keeps working while the tree is paused
	layer = 10


func _ready() -> void:
	var r := Game.PLAY_RECT
	_dim.color = Color(0, 0, 0, 0.6)
	_dim.position = r.position
	_dim.size = r.size
	_dim.visible = false
	add_child(_dim)
	_setup_label(_banner, 56, Vector2(r.position.x, 200))
	_setup_label(_title, 64, Vector2(r.position.x, 230))
	_setup_label(_sub, 26, Vector2(r.position.x, 340))


func _setup_label(l: Label, font_size: int, pos: Vector2) -> void:
	l.position = pos
	l.size = Vector2(Game.PLAY_RECT.size.x, 80)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 10)
	l.visible = false
	add_child(l)


func banner(text: String, seconds: float = 2.0) -> void:
	_banner.text = text
	_banner.visible = true
	await get_tree().create_timer(seconds).timeout
	_banner.visible = false


func prompt(title: String, sub: String) -> void:
	_dim.visible = true
	_title.text = title
	_title.visible = true
	_sub.text = sub
	_sub.visible = true
	_waiting = false
	await get_tree().create_timer(0.8).timeout # ignore button mashing
	_waiting = true


func _unhandled_input(event: InputEvent) -> void:
	if not _waiting:
		return
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and (key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER):
		_waiting = false
		_dim.visible = false
		_title.visible = false
		_sub.visible = false
		confirmed.emit()
