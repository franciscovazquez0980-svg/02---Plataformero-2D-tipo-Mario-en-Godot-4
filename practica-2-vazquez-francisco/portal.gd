# portal.gd
extends Area2D

# ¡NUEVO! Esta es la señal que tu script 'main' está esperando.
signal level_completed

var is_active = false
@onready var animated_sprite = $AnimatedSprite2D

func activate_portal():
	is_active = true
	animated_sprite.play("active")
	print("¡El portal ha sido activado!")

func _on_body_entered(body):
	# Solo funciona si el portal está activo Y si es el jugador.
	if is_active and body.is_in_group("player"):
		print("¡Nivel completado! Enviando señal a main.")
		# ¡CORREGIDO! En lugar de cambiar la escena, ahora emite la señal.
		level_completed.emit()
		# Desactivamos la colisión para que la señal no se emita múltiples veces.
		$CollisionShape2D.set_deferred("disabled", true)
