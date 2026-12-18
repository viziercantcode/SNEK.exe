extends Line2D

@onready var camera: Camera2D = $"../Camera2D"

@export var segment_count: int = 10 
@export var segment_length: int = 10
@export var starting_pos := Vector2(0,0)
@export var speed: float = 200.0
@export var turn_speed: float = 6.0
@export var show_points: bool = true

var direction := Vector2.RIGHT 
var pending_growth := []


func _ready() -> void:
	for i in segment_count:
		add_point(Vector2(starting_pos.x - i * segment_length, starting_pos.y - i * segment_length))


func _process(delta: float) -> void:
	var head_index := get_point_count() - 1
	var head := get_point_position(head_index)
	var point_count := get_point_count()
	var mouse_pos := to_local(get_global_mouse_position())
	
	camera.global_position = camera.global_position.lerp(head, 5.0 * delta)
	
	if head.distance_to(mouse_pos) > 5.0:
		var target := (mouse_pos - head).normalized()
		var turn := clampf(direction.angle_to(target), -turn_speed * delta, turn_speed * delta)
		direction = direction.rotated(turn)
		
	# Move snake head
	head += direction * speed * delta
	set_point_position(head_index, head)
	
	# Following points movement
	for point_index in range(point_count - 2, -1, -1):
		var current_point_pos: Vector2 = get_point_position(point_index)
		var ahead_point_pos: Vector2 = get_point_position(point_index + 1)
		
		# Do not move growing points
		if point_index in pending_growth:
			if current_point_pos.distance_to(ahead_point_pos) >= segment_length:
				pending_growth.erase(point_index)
			else:
				continue
		
		var offset := ahead_point_pos - current_point_pos
		
		if offset.length() > segment_length:
			set_point_position(point_index, ahead_point_pos - ((ahead_point_pos - current_point_pos).normalized() * segment_length))



func grow():
	# Generate new point at the last second point
	var tail := get_point_position(0) 
	
	add_point(tail, 1)
	pending_growth.append(0)
	
	# Update existing pending indices
	for i in range(pending_growth.size() - 1):
		pending_growth[i] += 1


func get_head_global_position() -> Vector2:
	return to_global(get_point_position(get_point_count() - 1))


func _draw() -> void:
	if not show_points:
		return
		
	for point_index in get_point_count():
		var point_position: Vector2 = get_point_position(point_index)
		draw_circle(point_position, 5, Color.RED)
