extends Node2D

const LASER_SCENE = preload("res://Scenes/laser.tscn")
const WAVE_INTERVAL: float = 4.5
const MIN_LASERS_PER_WAVE: int = 2
const MAX_LASERS_PER_WAVE: int = 4
const MIN_BEAM_LENGTH_RATIO: float = 0.35
const ENDPOINT_PADDING: float = 140.0

var rng := RandomNumberGenerator.new()
var spawn_timer := WAVE_INTERVAL


func _ready():
	rng.randomize()


func _process(delta):
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_wave()
		spawn_timer = WAVE_INTERVAL


func spawn_wave():
	var camera = get_viewport().get_camera_2d()
	var view_size = get_viewport_rect().size / (camera.zoom if camera else Vector2.ONE)
	var center = camera.get_screen_center_position() if camera else view_size * 0.5
	var bounds = Rect2(center - view_size * 0.5, view_size)
	var diagonal = view_size.length()
	var padding = diagonal + ENDPOINT_PADDING
	var minimum_length = diagonal * MIN_BEAM_LENGTH_RATIO

	for _i in range(rng.randi_range(MIN_LASERS_PER_WAVE, MAX_LASERS_PER_WAVE)):
		var start_side = rng.randi_range(0, 3)
		var start = random_edge_point(bounds, start_side)
		var finish = random_edge_point(bounds, (start_side + rng.randi_range(1, 3)) % 4)
		if start.distance_to(finish) < minimum_length:
			finish = random_edge_point(bounds, (start_side + 2) % 4)
		var direction = (finish - start).normalized()
		start -= direction * padding
		finish += direction * padding
		var beam = finish - start
		var laser = LASER_SCENE.instantiate()
		laser.global_position = (start + finish) * 0.5
		laser.global_rotation = beam.angle()
		laser.set("beam_length", beam.length())
		add_child(laser)

func random_edge_point(bounds: Rect2, side: int) -> Vector2:
	var along_edge = rng.randf()
	match side:
		0:
			return Vector2(lerpf(bounds.position.x, bounds.end.x, along_edge), bounds.position.y)
		1:
			return Vector2(bounds.end.x, lerpf(bounds.position.y, bounds.end.y, along_edge))
		2:
			return Vector2(lerpf(bounds.position.x, bounds.end.x, along_edge), bounds.end.y)
		3:
			return Vector2(bounds.position.x, lerpf(bounds.position.y, bounds.end.y, along_edge))
	return bounds.position
