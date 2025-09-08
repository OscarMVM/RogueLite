extends CharacterBody2D

const FRICTION = 0.15

@export var accerelation = 50
@export var max_speed = 100
@export var hp = 20
@export var maxhp = 20
@export var time = 0

var experience = 0
var experience_level = 1
var collected_experience = 0

@export var dash_speed: float = 200.0      # Velocidad durante el dash
@export var dash_duration: float = 0.5     # Duración del dash (segundos)
@export var dash_cooldown: float = 1.0     # Tiempo de espera entre dashes (segundos)

#Upgrades
var collected_upgrades = []
var upgrades_options = []
var armor = 0
var speed = 0
var spell_cooldown = 0
var spell_size = 0
var additional_attacks = 0

#Dash
var is_dashing: bool = false
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var dash_direction: Vector2 = Vector2.ZERO
@onready var dashSound = get_node("DashSound")
@onready var dash_particles: GPUParticles2D = $DashParticles


#Attacks
var sword = preload("res://characters/attack/sword.tscn")

#AttackNodes
@onready var swordTimer = get_node("%SwordTimer")
@onready var swordAttackTimer = get_node("%SwordAttackTimer")

# Sword
var sword_ammo = 0
var sword_baseammo = 1
var sword_attackspeed = 2.0
var sword_level = 1

#Enemy Related
var enemy_close = []

@onready var _animated_player = $AnimatedSprite2D

var animation_to_play = "idle"

#GUI
@onready var experience_bar: TextureProgressBar = %ExperienceBar
@onready var label_level: Label = %LabelLevel
@onready var level_up: Panel = %LevelUp
@onready var upgrade_option: VBoxContainer = %UpgradeOption
@onready var itemOptions = preload("res://utilities/item_option.tscn")
@onready var sound_level_up: AudioStreamPlayer = %SoundLevelUP
@onready var health_bar: TextureProgressBar = %HealthBar
@onready var label_timer: Label = %LabelTimer


func _ready():
	set_expbar(experience, calculate_experiencecap())
	_on_hurt_box_hurt(0,0,0)

func attack():
	if sword_level > 0 and enemy_close.size() > 0:
		swordTimer.wait_time = sword_attackspeed
		if swordTimer.is_stopped():
			swordTimer.start()

# Lógica para caminar (tu código de movimiento)
func walk_logic() -> void:
	var input_direction = Input.get_vector("left", "right", "up", "down")
	velocity = input_direction.normalized() * accerelation
	animation_to_play = ("run" if velocity.length() > 0.0 else "idle")
	
	if input_direction.x < 0:
		_animated_player.flip_h = true
		dash_particles.scale.x = -1
	elif input_direction.x > 0:
		_animated_player.flip_h = false
		dash_particles.scale.x = 1
		
	_animated_player.play(animation_to_play)
	
func _physics_process(_delta):
	attack()
	# Si se activa el dash, usamos la lógica de dash
	if is_dashing:
		dash_logic(_delta)
		dash_particles.emitting = true
	else:
		dash_particles.emitting = false
		# Inicia el dash si se presiona la acción y no está en cooldown
		if Input.is_action_just_pressed("dash") and dash_cooldown_timer <= 0:
			start_dash()
		# Ejecuta la lógica de caminar
		walk_logic()
	
	# Actualiza el cooldown del dash
	if dash_cooldown_timer > 0:
		dash_cooldown_timer -= _delta

	# Se aplica el movimiento
	move_and_slide()

# Lógica para actualizar el dash
func dash_logic(delta: float) -> void:
	_animated_player.play("dash")
	dash_timer -= delta
	if dash_timer <= 0:
		# Finaliza el dash y activa el cooldown
		is_dashing = false
		dash_cooldown_timer = dash_cooldown
	else:
		velocity = dash_direction * dash_speed

# Función para iniciar el dash
func start_dash() -> void:
	dashSound.play()
	if _animated_player.animation != "dash":
		_animated_player.play("dash")
	# Obtiene la dirección actual del input
	dash_direction = Input.get_vector("left", "right", "up", "down").normalized()
	# Si no hay dirección, asigna una por defecto (derecha)
	if dash_direction == Vector2.ZERO:
		dash_direction = Vector2.RIGHT
	is_dashing = true
	dash_timer = dash_duration

func _on_hurt_box_hurt(damage, _angle, _knockback) -> void:
	hp -= damage
	health_bar.max_value = maxhp
	health_bar.value = hp

func _on_sword_timer_timeout() -> void:
	sword_ammo += sword_baseammo
	swordAttackTimer.start()

func _on_sword_attack_timer_timeout() -> void:
	if sword_ammo > 0:
		var sword_attack = sword.instantiate()
		sword_attack.position = position
		sword_attack.target = get_random_target()
		sword_attack.level = sword_level
		add_child(sword_attack)
		sword_ammo -= 1
		var camera = get_node_or_null("Camera2D")
		if camera:
			camera.start_shake(1.0, 0.2)  # Ajusta la intensidad y duración según tu preferencia
		
		if sword_ammo > 0:
			swordAttackTimer.start()
		else:
			swordAttackTimer.stop()


func get_random_target():
	if enemy_close.size() > 0:
		return enemy_close.pick_random().global_position
	else:
		return Vector2.UP

#func _on_enemy_detection_area_area_entered(body):
	#if not enemy_close.has(body):
		#enemy_close.append(body)

func _on_enemy_detection_area_area_entered(body):
	if not enemy_close.has(body):
		enemy_close.append(body)
		# Si es el primer enemigo, inicia el ataque inmediatamente
		if enemy_close.size() == 1 and swordTimer.is_stopped():
			swordTimer.start()

func _on_enemy_detection_area_area_exited(body):
	if enemy_close.has(body):
		enemy_close.erase(body)

func _on_grab_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("Loot"):
		area.target = self

func _on_collect_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("Loot"):
		var gem_exp = area.collect()
		calculate_experience(gem_exp)

func calculate_experience(gem_exp):
	var exp_required = calculate_experiencecap()
	collected_experience += gem_exp
	if experience + collected_experience >= exp_required:
		collected_experience -= exp_required-experience
		experience_level += 1
		experience = 0
		levelup()
		exp_required = calculate_experiencecap()
	else:
		experience += collected_experience
		collected_experience = 0
		
	set_expbar(experience, exp_required)

func calculate_experiencecap():
	var exp_cap = experience_level
	if experience_level < 20:
		exp_cap = experience_level * 5
	elif experience_level < 40:
		exp_cap + 95 * (experience_level - 19) * 8
	else:
		exp_cap = 255 + (experience_level - 39) * 12

	return exp_cap

func set_expbar(set_value = 1, set_max_value = 100):
	experience_bar.value = set_value
	experience_bar.max_value = set_max_value

func levelup():
	sound_level_up.play()
	label_level.text = str("Level: ", experience_level)
	var tween = level_up.create_tween()
	tween.tween_property(level_up, "position", Vector2(220,50),0.2).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN)
	tween.play()
	level_up.visible = true
	var options = 0
	var optionsmax = 3
	while options < optionsmax:
		var option_choice = itemOptions.instantiate()
		option_choice.item = get_random_item() 
		upgrade_option.add_child(option_choice)
		options += 1
	get_tree().paused = true

func upgrade_character(upgrade):
	var option_children = upgrade_option.get_children()
	for i in option_children:
		i.queue_free()
	upgrades_options.clear()
	collected_upgrades.append(upgrade)
	level_up.visible = false
	level_up.position = Vector2(800, 50)
	get_tree().paused = false
	calculate_experience(0)


func get_random_item():
	var dblist = []
	for i in UpgradeDb.UPGRADES:
		if i in collected_upgrades: 
			pass
		elif i in upgrades_options:
			pass
		elif UpgradeDb.UPGRADES[i]["type"] == "item":
			pass
		elif UpgradeDb.UPGRADES[i]["prerequisite"].size() > 0:
			for n in UpgradeDb.UPGRADES[i]["prerequisite"]:
				if not n in collected_upgrades:
					pass
				else:
					dblist.append(i)
		else:
			dblist.append(i)
	if dblist.size() > 0:
		var randomItem = dblist.pick_random()
		upgrades_options.append(randomItem)
		return randomItem
	else:
		return null

func change_time(argTime = 0):
	time = argTime
	var get_minutes = int (time / 60.0)
	var get_seconds = time % 60
	if get_minutes < 10:
		get_minutes = str(0, get_minutes)
	if get_seconds < 10:
		get_seconds = str(0, get_seconds)
	label_timer.text = str(get_minutes, ":", get_seconds)
