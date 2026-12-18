extends Node2D

const ProjectileScene = preload("res://Scenes/projectile.tscn")
const MIN_INTERVAL: float = 0.45
const MAX_INTERVAL: float = 1.1
const SPAWN_MARGIN: float = 40.0
const AIM_AT_SNAKE_CHANCE: float = 0.4
const MIN_SPEED: float = 260.0
const MAX_SPEED: float = 430.0

@export var snake_path: NodePath = NodePath("../Snake/Line2D") #path.

var rng := RandomNumberGenerator.new()
var spawn_timer: float
var snake: Line2D


func _ready():
	rng.randomize()
	spawn_timer = rng.randf_range(0.6, 1.4)
	snake = get_node_or_null(snake_path) as Line2D


func _process(delta):
	spawn_timer -= delta
	if spawn_timer > 0.0:
		return
	var view_size = get_viewport_rect().size
	var camera = get_viewport().get_camera_2d()
	var center = camera.get_screen_center_position() if camera else view_size * 0.5
	var bounds = Rect2(center - view_size * 0.5, view_size).grow(SPAWN_MARGIN)
	var spawn_position = Vector2(rng.randf_range(bounds.position.x, bounds.end.x), rng.randf_range(bounds.position.y, bounds.end.y))

	match rng.randi_range(0, 3):
		0: spawn_position.y = bounds.position.y
		1: spawn_position.x = bounds.end.x
		2: spawn_position.y = bounds.end.y
		3: spawn_position.x = bounds.position.x

	var target = center + Vector2(
		rng.randf_range(-180.0, 180.0), rng.randf_range(-140.0, 140.0))
		

	if rng.randf() < AIM_AT_SNAKE_CHANCE and is_instance_valid(snake):
		target = snake.call("get_head_global_position")

	var projectile = ProjectileScene.instantiate()
	projectile.global_position = spawn_position
	projectile.velocity = (target - projectile.global_position).normalized() * rng.randf_range(MIN_SPEED, MAX_SPEED) #speed variation 
	projectile.radius = rng.randf_range(5.0, 9.0) #size variation
	add_child(projectile)
	spawn_timer = rng.randf_range(MIN_INTERVAL, MAX_INTERVAL)
