extends Area2D

@export_enum("Cooldown", "HitOnce", "DisableHitBox") var HurtBoxType = 0

@onready var collision = $CollisionShape2D
@onready var disableTimer = $DisableTimer

signal hurt(damage) # defining a custom signal here - Signal Up & Call Down

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("attack"): # if area that entered is a hitbox
		if not area.get("damage") == null:
			match HurtBoxType:
				0: # Cooldown
						collision.call_deferred("set", "disabled", true) # disable hurtbox collision
						disableTimer.start()
				1: # HitOnce
					pass # come back to later
				2: # DisableHitBox
					if area.has_method("tempdisable"):
						area.tempdisable()
			var damage = area.damage
			emit_signal("hurt", damage) # calling custom signal here
			if area.has_method("enemy_hit"):
				area.enemy_hit(1)


func _on_disable_timer_timeout() -> void:
	collision.call_deferred("set", "disabled", false) # reenable hurtbox collision
