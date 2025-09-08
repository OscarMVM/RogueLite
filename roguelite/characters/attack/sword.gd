extends Area2D


var level = 1
var hp = 1
var speed = 100
var damage = 5
var knockback_amount = 100
var attack_size = 1.0

var target = Vector2.ZERO
var angle = Vector2.ZERO


@onready var sprite = $Sprite2D
@onready var collision = $CollisionShape2D
@onready var player = get_tree().get_first_node_in_group("Player")
signal remove_from_array(object)

func _ready():
	angle = global_position.direction_to(target)
	rotation = angle.angle() + deg_to_rad(50)
	match level:
		1:
			hp = 3
			speed = 100
			damage = 5
			knockback_amount = 100
			attack_size = 1.0

	#var tween = create_tween()
	#tween.tween_property(self, "scale", Vector2(1,1) * attack_size, 1).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	#tween.play()
	
func _physics_process(_delta):
	position += angle*speed*_delta
	
func enemy_hit(charge = 1):
	hp -= charge
	if hp <= 0:
		emit_signal("remove_from_array", self)
		collision.call_deferred("set", "disabled", true)
		sprite.visible = false

func _on_timer_timeout():
	emit_signal("remove_from_array", self)
	sprite.visible = false
	queue_free()

func _on_sword_wind_finished() -> void:
	pass
