extends CharacterBody2D


@export var movement_speed = 40.0
@export var hp = 80

# Attacks
var iceSpear = preload("res://Player/Attack/ice_spear.tscn")

# Attack Nodes
@onready var iceSpearReloadTimer = $Attack/IceSpearReloadTimer
@onready var iceSpearAttackTimer = $Attack/IceSpearReloadTimer/IceSpearAttackTimer

# Ice Spear
var icespear_ammo = 0
var icespear_baseammo = 1
var icespear_attackspeed = 1.5
var icespear_level = 1

# Enemy Related
var enemy_close = []

@onready var sprite = $Sprite2D
@onready var walkTimer = $WalkTimer

func _ready() -> void:
	attack()


func _physics_process(_delta: float) -> void:
	movement()


func movement():
	var x_mov = Input.get_action_strength("right") - Input.get_action_strength("left")
	var y_mov = Input.get_action_strength("down") - Input.get_action_strength("up")
	var mov = Vector2(x_mov, y_mov)
	if mov.x > 0:
		sprite.flip_h = true
	elif mov.x < 0:
		sprite.flip_h = false
	
	if mov != Vector2.ZERO:
		if walkTimer.is_stopped():
			if sprite.frame >= sprite.hframes - 1:
				sprite.frame = 0
			else:
				sprite.frame += 1
			walkTimer.start()
	
	velocity = mov.normalized()*movement_speed # movement_speed is how many pixels it will move per frame 
	move_and_slide()


func attack() -> void:
	if icespear_level > 0:
		iceSpearReloadTimer.wait_time = icespear_attackspeed
		if iceSpearReloadTimer.is_stopped():
			iceSpearReloadTimer.start()

func _on_hurt_box_hurt(damage: Variant) -> void:
	hp -= damage
	print("Player HP: " + str(hp))


# Loading ammo
func _on_ice_spear_timer_timeout() -> void:
	icespear_ammo += icespear_baseammo
	iceSpearAttackTimer.start()


# Firing machine gun
func _on_ice_spear_attack_timer_timeout() -> void:
	if icespear_ammo > 0:
		var icespear_attack = iceSpear.instantiate()
		icespear_attack.position = position
		icespear_attack.target = get_random_target()
		icespear_attack.level = icespear_level
		add_child(icespear_attack)
		icespear_ammo -= 1
		if icespear_ammo > 0:
			iceSpearAttackTimer.start()
		else:
			iceSpearAttackTimer.stop()


func get_random_target() -> Vector2:
	if enemy_close.size() > 0:
		return enemy_close.pick_random().global_position
	else:
		return Vector2.UP


func _on_enemy_detection_area_body_entered(body: Node2D) -> void:
	if not enemy_close.has(body):
		enemy_close.append(body)


func _on_enemy_detection_area_body_exited(body: Node2D) -> void:
	if not enemy_close.has(body):
		enemy_close.erase(body)
