extends Control

func _on_game_1_button_pressed() -> void:
	get_tree().change_scene_to_file("res://game_1.tscn")

func _on_game_2_button_pressed() -> void:
	get_tree().change_scene_to_file("res://game_2.tscn")

func _on_quit_button_pressed() -> void:
	get_tree().quit()
