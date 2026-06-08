extends Control

@onready var score_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ScoreLabel

func _ready() -> void:
	if score_label:
		score_label.text = "Final Score: " + str(GameManager.score)

func _on_replay_button_pressed() -> void:
	GameManager.current_level = 1
	GameManager.reset_level()
	
	get_tree().change_scene_to_file("res://level1.tscn")

func _on_main_menu_button_pressed() -> void:
	GameManager.current_level = 1
	GameManager.reset_level()
	
	get_tree().change_scene_to_file("res://main_menu.tscn")
