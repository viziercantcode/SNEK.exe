extends Node2D

@export var warning_duration: float = 1.0
@export var firing_duration: float = 0.45
@export var beam_length: float = 1600.0
@export var fade_duration: float = 0.25

@onready var warning_glow: Line2D = $WarningGlow
@onready var warning_line: Line2D = $WarningLine
@onready var beam_glow: Line2D = $BeamGlow
@onready var beam_line: Line2D = $BeamLine
@onready var charge_sound: AudioStreamPlayer2D = $ChargeSound
@onready var firing_sound: AudioStreamPlayer2D = $LaserSound

var elapsed := 0.0
var has_fired := false


func _ready():
	var half_length = beam_length * 0.5
	var points = PackedVector2Array([Vector2(-half_length, 0.0), Vector2(half_length, 0.0)])
	for line in [warning_glow, warning_line, beam_glow, beam_line]:
		line.points = points

	beam_glow.hide()
	beam_line.hide()
	charge_sound.play()


func _process(delta):
	elapsed += delta
	if elapsed < warning_duration:
		var pulse = 0.45 + absf(sin(elapsed * 10.0)) * 0.55
		warning_glow.modulate.a = pulse
		warning_line.modulate.a = pulse
	elif elapsed < warning_duration + firing_duration:
		if not has_fired:
			warning_glow.hide()
			warning_line.hide()
			beam_glow.show()
			beam_line.show()
			firing_sound.play()
			has_fired = true
		var fade_time = maxf(fade_duration, 0.001)
		var alpha = clampf((warning_duration + firing_duration - elapsed) / fade_time, 0.0, 1.0)
		beam_glow.modulate.a = alpha
		beam_line.modulate.a = alpha
	else:
		queue_free()
