extends Control


func _on_reintentar_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/mapa/nivel.tscn")


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/interfaz/menu.tscn")
