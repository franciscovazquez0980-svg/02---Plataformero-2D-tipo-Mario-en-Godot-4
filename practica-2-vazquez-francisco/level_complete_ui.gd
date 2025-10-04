extends CanvasLayer

func  _on_button_pressed():
	# Primero quita la pausa
	get_tree().paused = false
	# Luego, cambia a la escena principal
	get_tree().change_scene_to_file("res://main.tscn")

func _on_quit_button_pressed():
	get_tree().quit()
