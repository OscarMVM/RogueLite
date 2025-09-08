extends Camera2D

@export var shake_intensity: float = 5.0  # Intensidad del temblor
@export var shake_duration: float = 0.2   # Duración en segundos

var shake_time = 0.0
var rng = RandomNumberGenerator.new()

func _process(delta):
	if shake_time > 0:
		shake_time -= delta
		offset = Vector2(rng.randf_range(-shake_intensity, shake_intensity), 
						 rng.randf_range(-shake_intensity, shake_intensity))
	else:
		offset = Vector2.ZERO

func start_shake(intensity: float, duration: float):
	shake_intensity = intensity
	shake_duration = duration
	shake_time = duration
