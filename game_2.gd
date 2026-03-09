extends Node2D

@export var choice_item: PackedScene
@export var num_originals: int = 1
@export var num_decoys: int = 8
@export var preview_seconds: float = 1.0
@export var blank_seconds: float = 0.5
@export var movement_on: bool = false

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

	# originals = the NEW items added in phase 2
	for i in range(num_originals):
		var o = choice_item.instantiate()
		var new_object_size = o.get_node("Icon").get_rect().size
		var offset_x = new_object_size.x / 2
		var offset_y = new_object_size.y / 2
		add_child(o)
		items.append(o)
		originals.append(o)

		o.is_original = true
		o.movement_mode = movement_on
		o.clicked.connect(_on_item_clicked)
		o.position = Vector2(
			randi_range(int(offset_x), int(screen_size.x - offset_x)),
			randi_range(int(offset_y), int(screen_size.y - offset_y))
		)

	# decoys = shown in both phases
	for i in range(num_decoys):
		var d = choice_item.instantiate()
		var new_object_size = d.get_node("Icon").get_rect().size
		var offset_x = new_object_size.x / 2
		var offset_y = new_object_size.y / 2
		add_child(d)
		items.append(d)
		decoys.append(d)

		d.is_original = false
		d.movement_mode = movement_on
		d.clicked.connect(_on_item_clicked)
		d.position = Vector2(
			randi_range(int(offset_x), int(screen_size.x - offset_x)),
			randi_range(int(offset_y), int(screen_size.y - offset_y))
		)

	# Phase 1: show decoys only
	for d in decoys:
		d.visible = true
	for o in originals:
		o.visible = false

	await get_tree().create_timer(preview_seconds).timeout

	# Phase 2: blank screen
	for it in items:
		it.visible = false

	await get_tree().create_timer(blank_seconds).timeout

	# Phase 3: show decoys again, plus originals
	for it in items:
		it.visible = true
		it.movement_mode = movement_on

	waiting_for_click = true


func _on_item_clicked(item) -> void:
	if not waiting_for_click:
		return

	# clicked an old item = fail
	if not item.is_original:
		waiting_for_click = false
		await feedback(item, false)
		await start_round()
		return

	# clicked a newly added item
	item.is_original = false
	originals_left -= 1

	await feedback(item, true)

	# optional: hide clicked correct items
	item.visible = false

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
