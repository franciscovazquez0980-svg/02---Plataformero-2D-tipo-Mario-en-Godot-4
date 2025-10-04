extends Control

# --- Nodos Hijos ---
@onready var start_button = $VBoxContainer/StartButton
@onready var quit_button = $VBoxContainer/QuitButton

func _ready():
	# Conecta las señales de los botones a las funciones
	start_button.pressed.connect(_on_start_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)

func _on_start_button_pressed():
	# Cambia a tu escena de juego principal.
	# ¡ASEGÚRATE DE QUE LA RUTA SEA CORRECTA!
	get_tree().change_scene_to_file("res://main.tscn")

func _on_quit_button_pressed():
	# Cierra el juego
	get_tree().quit()
