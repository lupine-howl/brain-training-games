extends Node2D

@export var choice_item: PackedScene
@export var num_originals: int = 1
@export var num_decoys: int = 8

@export var static_preview_seconds: float = 1.0
@export var originals_move_seconds: float = 1.0
@export var decoys_join_seconds: float = 1.0
@export var guess_delay_seconds: float = 0.2

var items: Array[Node] = []
var waiting_for_click := false
var originals_left: int = 0

func _ready() -> void:
	randomize()
	await start_round()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		print("ouch!")

func start_round() -> void:
	clear_round()

	var screen_size = get_viewport_rect().size
	originals_left = num_originals

	var originals: Array[Node] = []
	var decoys: Array[Node] = []

	# Create originals
	for i in range(num_originals):
		var o = choice_item.instantiate()
		add_child(o)
		items.append(o)
		originals.append(o)

		o.is_original = true
		o.movement_mode = false
		o.clicked.connect(_on_item_clicked)

		var new_object_size = o.get_node("Icon").get_rect().size
		var offset_x = new_object_size.x / 2
		var offset_y = new_object_size.y / 2

		o.position = Vector2(
			randi_range(int(offset_x), int(screen_size.x - offset_x)),
			randi_range(int(offset_y), int(screen_size.y - offset_y))
		)

	# Create decoys
	for i in range(num_decoys):
		var d = choice_item.instantiate()
		add_child(d)
		items.append(d)
		decoys.append(d)

		d.is_original = false
		d.movement_mode = false
		d.clicked.connect(_on_item_clicked)

		var new_object_size = d.get_node("Icon").get_rect().size
		var offset_x = new_object_size.x / 2
		var offset_y = new_object_size.y / 2

		d.position = Vector2(
			randi_range(int(offset_x), int(screen_size.x - offset_x)),
			randi_range(int(offset_y), int(screen_size.y - offset_y))
		)

	# Phase 1: originals visible and static
	for o in originals:
		o.visible = true
	for d in decoys:
		d.visible = false

	await get_tree().create_timer(static_preview_seconds).timeout

	# Phase 2: originals move alone
	for o in originals:
		o.movement_mode = true

	await get_tree().create_timer(originals_move_seconds).timeout

	# Phase 3: decoys appear and move too
	for d in decoys:
		d.visible = true
		d.movement_mode = true

	await get_tree().create_timer(decoys_join_seconds).timeout

	# Phase 4: everything stops, then player guesses
	for it in items:
		it.movement_mode = false

	await get_tree().create_timer(guess_delay_seconds).timeout

	waiting_for_click = true


func _on_item_clicked(item) -> void:
	if not waiting_for_click:
		return

	# clicked a decoy = instant fail
	if not item.is_original:
		waiting_for_click = false
		await feedback(item, false)
		await start_round()
		return

	# clicked an original
	item.is_original = false
	originals_left -= 1

	await feedback(item, true)

	if originals_left <= 0:
		waiting_for_click = false
		await start_round()


func feedback(item, correct: bool) -> void:
	if correct:
		item.scale = Vector2(1.6, 1.6)
		item.modulate = Color(0, 1, 0)
	else:
		item.scale = Vector2(0.7, 0.7)
		item.modulate = Color(1, 0.2, 0.2)

	await get_tree().create_timer(0.25).timeout


func clear_round() -> void:
	for it in items:
		if is_instance_valid(it):
			it.queue_free()
	items.clear()
	waiting_for_click = false
	originals_left = 0
