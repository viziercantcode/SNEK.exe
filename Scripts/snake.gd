
extends Node2D

#movement values
const SPEED: float = 225.0
const TURN_SPEED: float = 6.0
const BODY_WIDTH: float = 25.0
const SEGMENT_SPACING: float = 5.0
const SEGMENT_COUNT: int = 10 #initial size

var direction: Vector2 = Vector2.RIGHT
var snake: Array[Vector2] = []

var body_line: Line2D
var outline: Line2D
var curve := Curve2D.new()
@onready var camera: Camera2D = $Camera2D

func _ready():
	for i in range(SEGMENT_COUNT):
		snake.append(Vector2(400 - i * SEGMENT_SPACING, 300))
	outline = create_body_line(BODY_WIDTH + 8.0, Color("#123b20")) #outline col
	body_line = create_body_line(BODY_WIDTH, Color("#39d353")) #base col

func _process(delta):
	camera.position = snake[0]
	var target = get_global_mouse_position()

	if snake[0].distance_to(target) > 5.0:
		var desired = (target - snake[0]).normalized()
		var turn = clampf(direction.angle_to(desired), -TURN_SPEED * delta, TURN_SPEED * delta)
		direction = direction.rotated(turn)

	# Move snake head
	snake[0] += direction * SPEED * delta
	
	for i in range(1, snake.size()):
		snake[i] = snake[i].move_toward(
			snake[i - 1],
			max(0.0, snake[i].distance_to(snake[i - 1]) - SEGMENT_SPACING)
		)
	update_body()


func update_body():
	curve.clear_points()
	for point in snake:
		curve.add_point(point)

	body_line.clear_points()
	outline.clear_points()
	for point in curve.get_baked_points():
		var local_point = to_local(point)
		body_line.add_point(local_point)
		outline.add_point(local_point)


func create_body_line(width: float, color: Color) -> Line2D:
	var line := Line2D.new()
	line.width = width
	line.default_color = color
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	line.antialiased = true
	add_child(line)
	return line

func get_head_global_position() -> Vector2:
	return to_global(snake[0])

func grow():
	var tail_direction = (snake[-1] - snake[-2]).normalized()
	snake.append(snake[-1] + tail_direction * SEGMENT_SPACING)
