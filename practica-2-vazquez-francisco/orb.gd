extends Area2D

signal orb_collected(orb_id)

# Variable para asignar un ID (0, 1, o 2) a cada orbe en el editor
@export var orb_id: int = 0

# Referencia al nodo Sprite2D. ¡Asegúrate de que tu nodo se llame así!
@onready var sprite = $Sprite2D

func _ready():
	# Define los colores para cada ID
	var colors = [
		Color("6d8dff"), # Azul (ID 0)
		Color("6dff7e"), # Rojo (ID 1)
		Color("e5001bff")  # Verde (ID 2)
	]

	# Asigna el color al sprite basado en el orb_id
	if orb_id >= 0 and orb_id < colors.size():
		sprite.modulate = colors[orb_id]

func _on_body_entered(body):
	# Esta función solo se ejecutará si la Collision Mask está bien configurada
	emit_signal("orb_collected", orb_id)
	queue_free()
