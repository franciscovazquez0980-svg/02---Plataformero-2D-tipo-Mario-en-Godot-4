extends Area2D

func _on_body_entered(body):
	# Revisa si el cuerpo que entró es el jugador (usando un grupo o un método).
	if body.is_in_group("player"):
		# Llama a la función que creamos en el script del jugador.
		body.collect_fire_power()
		# El objeto desaparece después de ser recogido.
		queue_free()
