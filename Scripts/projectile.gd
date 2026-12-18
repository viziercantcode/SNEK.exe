extends Node2D

var velocity := Vector2.ZERO
var radius := 7.0
var lifetime := 5.0

@onready var sprite: Sprite2D = $Sprite2D


func _ready():
	sprite.scale = Vector2.ONE * (radius / 16.0)
	rotation = velocity.angle()


func _process(delta):
	global_position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
