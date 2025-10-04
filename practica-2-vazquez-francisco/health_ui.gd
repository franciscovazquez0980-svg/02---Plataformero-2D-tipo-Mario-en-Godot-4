# HealthUI.gd
extends Control

# --- VARIABLES ---
# Carga las texturas de los corazones desde tus archivos del proyecto.
# ¡IMPORTANTE! Asegúrate de que las rutas ("res://...") sean correctas.
var heart_full_texture = preload("C:/Users/Franc/Documents/Praticas/Practica_2/practica-2-vazquez-francisco/Art/vida100.png")
var heart_empty_texture = preload("C:/Users/Franc/Documents/Praticas/Practica_2/practica-2-vazquez-francisco/Art/vida0.png")

@onready var hearts_container = $HeartsContainer

# --- FUNCIONES ---

# Esta función se llama desde el Player para crear los corazones al inicio.
func setup_hearts(max_health: int):
	# Borra cualquier corazón que pudiera existir de antes.
	for child in hearts_container.get_children():
		child.queue_free()
	
	# Crea un corazón por cada punto de vida máxima.
	for i in range(max_health):
		var heart_icon = TextureRect.new()
		heart_icon.texture = heart_full_texture # Empiezan llenos.
		hearts_container.add_child(heart_icon)

# Esta función se conecta a la señal del Player y actualiza los corazones.
func set_health(player_health: int):
	var hearts = hearts_container.get_children()
	for i in range(len(hearts)):
		if i < player_health:
			# Si el índice del corazón es menor que la vida actual, está lleno.
			hearts[i].texture = heart_full_texture
		else:
			# Si no, está vacío.
			hearts[i].texture = heart_empty_texture
