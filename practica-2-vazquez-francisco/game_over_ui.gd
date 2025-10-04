extends CanvasLayer

func _on_reintentar_pressed():
	print("¡Botón presionado! Intentando cambiar de escena...")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main.tscn")

# ¡CORREGIDO! Esta línea estaba mal alineada.
func _on_quit_button_pressed():
	get_tree().quit()
