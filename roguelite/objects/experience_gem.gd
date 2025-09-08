extends Area2D


@export var experience = 1

@onready var collision = $CollisionShape2D
@onready var sound = $SoundCollected
@onready var sprite = $AnimatedSprite2D

var target = null
var speed = 0

func  _ready():
	sprite.play("gem")

func _physics_process(_delta):
	if target != null:
		global_position = global_position.move_toward(target.global_position, speed)
		speed += 2*_delta
		
func collect():
	sound.play()
	collision.call_deferred("set", "disabled", true)
	sprite.visible = false
	return experience


func _on_sound_collected_finished() -> void:
	queue_free()
