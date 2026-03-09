extends Area2D

signal clicked(item)

@export var movement_mode: bool = false
@export var drift_speed: float = 60.0

var is_original: bool = false
var vel: Vector2 = Vector2.ZERO

func _ready():
	input_event.connect(_on_input_event)

	# give each item a random drift direction
	vel = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() * drift_speed

func _process(delta: float) -> void:
	if not movement_mode:
		return

	position += vel * delta

	# bounce off screen edges (keeps drifting around)
	var s := get_viewport_rect().size
	if position.x < 0 or position.x > s.x:
		vel.x *= -1
	if position.y < 0 or position.y > s.y:
		vel.y *= -1

	# clamp so it stays on screen
	position.x = clamp(position.x, 0.0, s.x)
	position.y = clamp(position.y, 0.0, s.y)

func _on_input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		emit_signal("clicked", self)

		# small click feedback
		scale = Vector2(1.2, 1.2)
		await get_tree().create_timer(0.08).timeout
		scale = Vector2.ONE
