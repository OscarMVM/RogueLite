extends CharacterBody2D

@export var accerelation = 40
@export var max_speed = 100
@export var hp = 10
@export var knockback_recovery = 3.5
@export var experience = 1
var knockback = Vector2.ZERO

@onready var player = get_tree().get_first_node_in_group("Player")
@onready var loot_base = get_tree().get_first_node_in_group("Loot")
@onready var _animated_enemy = $AnimatedSprite2D
@onready var damage_numbers_position = $DamageNumberPosition
@onready var sound_hit = $SoundHit

var animation_to_play = "idle"

var death_anim = preload("res://enemies/explosion.tscn")
var exp_gem = preload("res://objects/experience_gem.tscn")

signal remove_from_array(object)

func _physics_process(_delta):
	knockback = knockback.move_toward(Vector2.ZERO, knockback_recovery)
	var move_direction = global_position.direction_to(player.global_position)
	velocity = move_direction * accerelation
	velocity += knockback
	animation_to_play = ("run" if velocity.length() > 0.0 else "idle")
	
	if move_direction.x < 0:
		_animated_enemy.flip_h = true
	elif move_direction.x > 0: 
		_animated_enemy.flip_h = false
	
	_animated_enemy.play(animation_to_play)
	move_and_slide()

func death():
	emit_signal("remove_from_array", self)
	var enemy_death = death_anim.instantiate()
	enemy_death.scale = _animated_enemy.scale
	enemy_death.global_position = global_position
	get_parent().call_deferred("add_child", enemy_death)
	var new_gem = exp_gem.instantiate()
	new_gem.global_position = global_position
	new_gem.experience = experience
	loot_base.call_deferred("add_child", new_gem)
	queue_free()

func _on_hurt_box_hurt(damage, angle, knockback_amount):
	hp -= damage
	knockback = angle * knockback_amount
	DamageNumbers.display_number(damage,damage_numbers_position.global_position, false)
	if hp <= 0:
		death()
	else:
		sound_hit.play()
