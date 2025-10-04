extends StaticBody2D

@onready var animated_sprite = $AnimatedSprite2D
@onready var colision = $CollisionShape2D
@onready var timer_destruccion = $TimerDestruccion
@onready var timer_regeneracion = $TimerRegeneracion
@onready var area_sensor = $Area2D

# Esta función se conectará a la señal "body_entered" del Area2D
func _on_area_2d_body_entered(body):
	# Revisa si el cuerpo que entró en el sensor pertenece al grupo "player".
	if body.is_in_group("player"):
		# Si ya se está destruyendo, no hacer nada.
		if not timer_destruccion.is_stopped():
			return

		# Inicia la animación de destrucción y el contador.
		animated_sprite.play("destruyendo")
		timer_destruccion.start()

# --- El resto del código es exactamente el mismo ---

func _ready():
	animated_sprite.play("default")

func _on_timer_destruccion_timeout():
	destruir_plataforma()

func destruir_plataforma():
	animated_sprite.hide()
	colision.set_deferred("disabled", true)
	timer_regeneracion.start()

func _on_timer_regeneracion_timeout():
	regenerar_plataforma()

func regenerar_plataforma():
	animated_sprite.show()
	colision.set_deferred("disabled", false)
	animated_sprite.play("regenerando")

func _on_animated_sprite_2d_animation_finished():
	if animated_sprite.get_animation() == "regenerando":
		animated_sprite.play("default")
