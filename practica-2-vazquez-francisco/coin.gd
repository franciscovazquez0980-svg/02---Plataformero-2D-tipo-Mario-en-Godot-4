# En coin.gd
extends Area2D

signal coin_collected

# Referencia al nodo AnimatedSprite2D
@onready var animated_sprite = $AnimatedSprite2D # Asegúrate que tu nodo se llame "AnimatedSprite2D"

func _ready():
	# Asegúrate de que la animación "idle" se esté reproduciendo al iniciar.
	# Esto es opcional si ya usaste "Autoplay On Load" en el editor,
	# pero no está de más tenerlo aquí para mayor claridad.
	animated_sprite.play("idle")


func _on_body_entered(body):
	# Revisa si el cuerpo que entró pertenece al grupo "player"
	if body.is_in_group("player"):
		emit_signal("coin_collected")
		queue_free() # La moneda se autodestruye
