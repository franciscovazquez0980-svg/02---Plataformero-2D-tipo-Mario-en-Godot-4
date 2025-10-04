extends Node

# --- Precarga las escenas de UI ---
const GameOverUI = preload("res://game_over_ui.tscn")
const LevelCompleteUI = preload("res://level_complete_ui.tscn")

# --- Referencias a Nodos ---
@onready var player = $player
@onready var portal = $Portal
@onready var hud = $HUD # Suponiendo que tu HUD normal sigue ahí
@onready var health_ui = $CanvasLayer/HealthUI

# --- Variables para Orbes ---
var orbs_collected_count = 0
const ORBS_NEEDED = 3

func _ready():
	print("Buscando al jugador: ", player)
	print("Buscando el portal: ", portal)
	player.health_changed.connect(health_ui.set_health)
	
	# 2. ¡NUEVO! Cuando el jugador muere, muestra la pantalla de Game Over
	player.player_died.connect(_on_player_died)
	
	# 3. ¡NUEVO! Cuando se completa el nivel, muestra la pantalla de victoria
	portal.level_completed.connect(_on_level_completed)

	# El resto de tus conexiones para monedas, orbes, etc.
	var coins = get_tree().get_nodes_in_group("coins")
	for coin in coins:
		coin.coin_collected.connect(hud.update_score)

	var orbs = get_tree().get_nodes_in_group("orbs")
	for orb in orbs:
		orb.orb_collected.connect(_on_orb_collected)
	
	# Inicializa la vida en la UI
	health_ui.setup_hearts(player.max_health)
	health_ui.set_health(player.current_health)

# --- ¡NUEVAS FUNCIONES! ---

func _on_player_died():
	# Pausa el juego
	get_tree().paused = true
	# Crea una instancia de la pantalla de Game Over
	var game_over_screen = GameOverUI.instantiate()
	# La añade a la escena
	add_child(game_over_screen)

func _on_level_completed():
	# Pausa el juego
	get_tree().paused = true
	# Crea una instancia de la pantalla de Victoria
	var level_complete_screen = LevelCompleteUI.instantiate()
	# La añade a la escena
	add_child(level_complete_screen)


# --- Tus funciones existentes ---

func _on_coin_collected():
	hud.update_score()

func _on_orb_collected(orb_id):
	orbs_collected_count += 1
	hud.show_orb(orb_id)
	if orbs_collected_count >= ORBS_NEEDED:
		portal.activate_portal()
