extends Node2D

const PICKUP_DISTANCE: float = 24.0
const EDGE_MARGIN: float = 40.0 #so it doesnt spawn at the edge

@export var snake_path: NodePath = NodePath("../Snake/Line2D")
var snake: Line2D


func _ready() -> void:
	snake = get_node_or_null(snake_path) as Node2D
	move_to_random_spot()


func _process(_delta) -> void:
	if global_position.distance_to(snake.call("get_head_global_position")) < PICKUP_DISTANCE:
		snake.call("grow")
		get_node("../HUD/Score").call("add_apple")
		move_to_random_spot()


func move_to_random_spot():
	var size = get_viewport_rect().size
	var camera = get_viewport().get_camera_2d()
	var center = camera.get_screen_center_position() if camera else size * 0.5
	
	global_position = Vector2(
		randf_range(-size.x * 0.5 + EDGE_MARGIN, size.x * 0.5 - EDGE_MARGIN),
		randf_range(-size.y * 0.5 + EDGE_MARGIN, size.y * 0.5 - EDGE_MARGIN)
	)
	global_position += center
