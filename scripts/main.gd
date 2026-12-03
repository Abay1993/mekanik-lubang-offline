extends Node2D

const ROUND_LENGTH := 60.0
const START_RADIUS := 25.0
const MAX_RADIUS := 92.0
const TARGET_ITEMS := 78

var rng := RandomNumberGenerator.new()
var player_position := Vector2.ZERO
var target_position := Vector2.ZERO
var hole_radius := START_RADIUS
var score := 0
var best_score := 0
var time_left := ROUND_LENGTH
var items: Array[Dictionary] = []
var game_over := false
var held := false
var elapsed := 0.0

var palette := [
	Color("#ff6b6b"), Color("#ffd166"), Color("#06d6a0"),
	Color("#4cc9f0"), Color("#b388ff"), Color("#f78c6b")
]

func _ready() -> void:
	rng.randomize()
	_load_best()
	_start_round()
	set_process(true)

func _start_round() -> void:
	var size := get_viewport_rect().size
	player_position = size * 0.5
	target_position = player_position
	hole_radius = START_RADIUS
	score = 0
	time_left = ROUND_LENGTH
	game_over = false
	held = false
	items.clear()
	for i in range(TARGET_ITEMS):
		_spawn_item()
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	if game_over:
		queue_redraw()
		return

	time_left = maxf(0.0, time_left - delta)
	if time_left <= 0.0:
		_end_round()
		return

	var move_direction := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move_direction.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move_direction.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move_direction.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move_direction.y += 1.0
	if move_direction.length_squared() > 0.0:
		target_position = player_position + move_direction.normalized() * 180.0

	var arena := _arena_rect()
	target_position.x = clampf(target_position.x, arena.position.x + 12.0, arena.end.x - 12.0)
	target_position.y = clampf(target_position.y, arena.position.y + 12.0, arena.end.y - 12.0)
	player_position = player_position.move_toward(target_position, 430.0 * delta)
	_collect_items()
	while items.size() < TARGET_ITEMS:
		_spawn_item()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if game_over and event.pressed:
			_start_round()
			return
		held = event.pressed
		if event.pressed:
			_set_target(event.position)
	elif event is InputEventScreenDrag:
		if not game_over:
			_set_target(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if game_over and event.pressed:
			_start_round()
			return
		held = event.pressed
		if event.pressed:
			_set_target(event.position)
	elif event is InputEventMouseMotion and held and not game_over:
		_set_target(event.position)

func _set_target(position: Vector2) -> void:
	var arena := _arena_rect()
	target_position = Vector2(
		clampf(position.x, arena.position.x + 12.0, arena.end.x - 12.0),
		clampf(position.y, arena.position.y + 12.0, arena.end.y - 12.0)
	)

func _arena_rect() -> Rect2:
	var size := get_viewport_rect().size
	return Rect2(Vector2(30.0, 118.0), Vector2(size.x - 60.0, size.y - 218.0))

func _spawn_item() -> void:
	var arena := _arena_rect()
	var position := Vector2.ZERO
	for attempt in range(12):
		position = Vector2(
			rng.randf_range(arena.position.x + 18.0, arena.end.x - 18.0),
			rng.randf_range(arena.position.y + 18.0, arena.end.y - 18.0)
		)
		if position.distance_to(player_position) > hole_radius + 75.0:
			break
	var radius := rng.randf_range(7.0, 23.0)
	items.append({
		"position": position,
		"radius": radius,
		"kind": rng.randi_range(0, 2),
		"color": palette[rng.randi_range(0, palette.size() - 1)],
		"points": int(round(radius * 2.0))
	})

func _collect_items() -> void:
	for i in range(items.size() - 1, -1, -1):
		var item: Dictionary = items[i]
		var radius: float = item["radius"]
		if radius <= hole_radius * 0.58 and player_position.distance_to(item["position"]) < hole_radius * 0.72:
			score += int(item["points"])
			hole_radius = minf(MAX_RADIUS, hole_radius + maxf(0.8, radius * 0.11))
			items.remove_at(i)

func _end_round() -> void:
	game_over = true
	if score > best_score:
		best_score = score
		_save_best()
	queue_redraw()

func _draw() -> void:
	var size := get_viewport_rect().size
	var arena := _arena_rect()
	_draw_background(size)
	_draw_hud(size)

	draw_rect(arena, Color("#101e31"), true)
	draw_rect(arena, Color("#263b53"), false, 3.0)
	_draw_arena_marks(arena)
	for item in items:
		_draw_item(item)
	_draw_hole()
	if game_over:
		_draw_game_over(size)

func _draw_background(size: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#09111f"), true)
	for i in range(34):
		var x := fposmod(float(i * 127 + 31), size.x)
		var y := fposmod(float(i * 211 + 17), size.y)
		var twinkle := 0.18 + 0.16 * (0.5 + 0.5 * sin(elapsed * 1.6 + float(i)))
		draw_circle(Vector2(x, y), 1.5, Color(0.45, 0.65, 0.9, twinkle))

func _draw_hud(size: Vector2) -> void:
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(32, 54), "POCKET PIT", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("#f3f7ff"))
	draw_string(font, Vector2(34, 82), "GROW BIG. EAT THE ARENA.", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#8ca2bd"))
	draw_string(font, Vector2(size.x - 32, 54), "%02d" % int(ceil(time_left)), HORIZONTAL_ALIGNMENT_RIGHT, -1, 30, Color("#ffd166"))
	draw_string(font, Vector2(35, 108), "SCORE  %05d" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ffffff"))
	draw_string(font, Vector2(size.x - 32, 108), "BEST  %05d" % best_score, HORIZONTAL_ALIGNMENT_RIGHT, -1, 14, Color("#8ca2bd"))
	var bar := Rect2(Vector2(32, 90), Vector2(size.x - 64, 5))
	draw_rect(bar, Color("#263b53"), true)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * (time_left / ROUND_LENGTH), bar.size.y)), Color("#06d6a0"), true)
	draw_string(font, Vector2(size.x * 0.5, size.y - 37), "DRAG TO MOVE  ·  SWALLOW SMALLER OBJECTS", HORIZONTAL_ALIGNMENT_CENTER, size.x - 40, 12, Color("#8ca2bd"))

func _draw_arena_marks(arena: Rect2) -> void:
	var grid_color := Color(0.24, 0.36, 0.49, 0.18)
	for x in range(int(arena.position.x + 40), int(arena.end.x), 48):
		draw_line(Vector2(x, arena.position.y + 1), Vector2(x, arena.end.y - 1), grid_color, 1.0)
	for y in range(int(arena.position.y + 40), int(arena.end.y), 48):
		draw_line(Vector2(arena.position.x + 1, y), Vector2(arena.end.x - 1, y), grid_color, 1.0)

func _draw_item(item: Dictionary) -> void:
	var position: Vector2 = item["position"]
	var radius: float = item["radius"]
	var color: Color = item["color"]
	var kind: int = item["kind"]
	draw_circle(position + Vector2(0, 3), radius + 1, Color(0, 0, 0, 0.28))
	if kind == 0:
		draw_circle(position, radius, color)
		draw_circle(position + Vector2(-radius * 0.28, -radius * 0.3), radius * 0.25, Color(1, 1, 1, 0.48))
	elif kind == 1:
		var rect := Rect2(position - Vector2(radius * 0.78, radius * 0.78), Vector2(radius * 1.56, radius * 1.56))
		draw_rect(rect, color, true)
		draw_rect(rect, color.lightened(0.24), false, 2.0)
	else:
		var points := PackedVector2Array([
			position + Vector2(0, -radius),
			position + Vector2(radius * 0.92, radius * 0.72),
			position + Vector2(-radius * 0.92, radius * 0.72)
		])
		draw_colored_polygon(points, color)

func _draw_hole() -> void:
	draw_circle(player_position + Vector2(0, 7), hole_radius + 4, Color(0, 0, 0, 0.35))
	draw_circle(player_position, hole_radius + 6, Color("#52677f"))
	draw_circle(player_position, hole_radius, Color("#02050a"))
	draw_arc(player_position, hole_radius + 4, 0.0, TAU, 48, Color("#91a7c2"), 2.0)
	draw_circle(player_position + Vector2(-hole_radius * 0.27, -hole_radius * 0.23), maxf(2.0, hole_radius * 0.08), Color(0.58, 0.72, 0.9, 0.32))

func _draw_game_over(size: Vector2) -> void:
	var panel_size := Vector2(minf(size.x - 56.0, 460.0), 250.0)
	var panel := Rect2((size - panel_size) * 0.5, panel_size)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.56), true)
	draw_rect(panel, Color("#14243a"), true)
	draw_rect(panel, Color("#3d5977"), false, 2.0)
	var font := ThemeDB.fallback_font
	var center_x := size.x * 0.5
	draw_string(font, Vector2(center_x, panel.position.y + 57), "ROUND COMPLETE", HORIZONTAL_ALIGNMENT_CENTER, -1, 25, Color("#f3f7ff"))
	draw_string(font, Vector2(center_x, panel.position.y + 111), "SCORE  %05d" % score, HORIZONTAL_ALIGNMENT_CENTER, -1, 23, Color("#ffd166"))
	draw_string(font, Vector2(center_x, panel.position.y + 151), "BEST  %05d" % best_score, HORIZONTAL_ALIGNMENT_CENTER, -1, 16, Color("#a8bbd2"))
	draw_string(font, Vector2(center_x, panel.position.y + 205), "TAP TO PLAY AGAIN", HORIZONTAL_ALIGNMENT_CENTER, -1, 14, Color("#06d6a0"))

func _load_best() -> void:
	var config := ConfigFile.new()
	if config.load("user://save.cfg") == OK:
		best_score = int(config.get_value("scores", "best", 0))

func _save_best() -> void:
	var config := ConfigFile.new()
	config.set_value("scores", "best", best_score)
	config.save("user://save.cfg")
