extends CanvasLayer

var score = 0
@onready var score_label = $ScoreLabel

# Asegúrate que la ruta a los iconos sea correcta según tu escena
@onready var orb_icons = [
	$HBoxContainer/OrbIcon1,
	$HBoxContainer/OrbIcon2,
	$HBoxContainer/OrbIcon3
]
# --- ¡NUEVO! ---
# Referencia al nuevo icono de poder de fuego.
# ¡Asegúrate de que la ruta "HBoxContainer/FirePowerIcon" sea correcta!
@onready var fire_power_icon = $HBoxContainer/FirePowerIcon


func _ready():
	# --- ¡NUEVO! ---
	# Hacemos el icono semi-transparente al iniciar el juego.
	fire_power_icon.modulate.a = 0.2


# Esta función se llama para actualizar el contador de monedas
func update_score():
	score += 1
	score_label.text = "Gemas: " + str(score)

# Esta función "enciende" el ícono del orbe correspondiente
func show_orb(orb_index):
	if orb_index >= 0 and orb_index < orb_icons.size():
		var icon = orb_icons[orb_index]
		icon.modulate.a = 1.0 # Pone la opacidad al 100%

# --- ¡NUEVO! ---
# Esta función se llamará cuando el jugador recoja el poder de fuego.
func show_fire_power():
	print("HUD: Mostrando icono de poder de fuego.")
	fire_power_icon.modulate.a = 1.0
