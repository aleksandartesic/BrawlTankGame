extends Node

func _ready() -> void:
	$Panel/VBoxContainer/Easy.grab_focus()

func _on_easy_pressed() -> void:
	GameManager.set_difficulty_from_string("easy")
	get_tree().change_scene_to_file("res://Scene/PlayGround.tscn")

func _on_medium_pressed() -> void:
	GameManager.set_difficulty_from_string("medium")
	get_tree().change_scene_to_file("res://Scene/PlayGround.tscn")

func _on_hard_pressed() -> void:
	GameManager.set_difficulty_from_string("hard")
	get_tree().change_scene_to_file("res://Scene/PlayGround.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://Scene/MainMenu.tscn")
