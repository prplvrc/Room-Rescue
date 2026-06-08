extends CanvasLayer

@export var time_left: float = 60.0

@onready var settings_popup: PanelContainer = $SettingsPopup
@onready var music_slider: HSlider = $SettingsPopup/MarginContainer/VBoxContainer/HBoxContainer/MusicSlider
@onready var sfx_slider: HSlider = $SettingsPopup/MarginContainer/VBoxContainer/HBoxContainer2/SFXSlider

func _ready() -> void:
	set_process(true)
	
	if settings_popup:
		settings_popup.visible = false
		
	if music_slider:
		var master_bus = AudioServer.get_bus_index("Master")
		music_slider.value = db_to_linear(AudioServer.get_bus_volume_db(master_bus))

func _process(delta: float) -> void:
	if GameManager.remaining_items <= 0:
		set_process(false)
		return

	if time_left > 0:
		time_left -= delta

		var total_seconds: int = max(0, ceil(time_left))
		var minutes: int = total_seconds / 60
		var seconds: int = total_seconds % 60

		$TimerLabel.text = "TIME\n%02d:%02d" % [minutes, seconds]
	else:
		$TimerLabel.text = "TIME\n00:00"
		trigger_lose_condition()


	$ScoreLabel.text = "SCORE\n" + str(GameManager.score)


	$LevelLabel.text = "LEVEL " + str(GameManager.current_level)

	var total_level_items: int = 6 if GameManager.current_level == 3 else 4
	$RemainingLabel.text = "MESS LEFT\n" + str(GameManager.remaining_items) + "/" + str(total_level_items)
	

	if GameManager.combo_multiplier > 1:
		$ComboLabel.text = "COMBO x%d\n(%.1fs)" % [GameManager.combo_multiplier, GameManager.combo_timer]
		$ComboLabel.show()
	else:
		$ComboLabel.hide()

	update_objectives()


func update_objectives() -> void:
	var checklist_text := "OBJECTIVES\n\n"
	
	var shirts_done: int = GameManager.level_3_cleaned["shirt"]
	var books_done: int = GameManager.level_3_cleaned["book"]

	if GameManager.current_level == 3:
		checklist_text += ("☑ " if shirts_done >= 2 else "☐ ") + "T-Shirts (" + str(shirts_done) + "/2)\n"
	else:
		checklist_text += ("☑ " if GameManager.completed_items["shirt"] else "☐ ") + "T-Shirt\n"

	if GameManager.current_level == 3:
		checklist_text += ("☑ " if books_done >= 2 else "☐ ") + "Books (" + str(books_done) + "/2)\n"
	else:
		checklist_text += ("☑ " if GameManager.completed_items["book"] else "☐ ") + "Book\n"

	checklist_text += ("☑ " if GameManager.completed_items["pizza"] else "☐ ") + "Pizza Box\n"

	checklist_text += ("☑ " if GameManager.completed_items["toy"] else "☐ ") + "Teddy Bear"

	$ObjectivesLabel.text = checklist_text

func trigger_lose_condition() -> void:
	set_process(false)
	print("INSPECTION FAILED! Out of time.")
	get_tree().change_scene_to_file("res://lose_screen.tscn")



func _on_settings_button_pressed() -> void:
	settings_popup.visible = true
	get_tree().paused = true 

func _on_close_settings_button_pressed() -> void:
	settings_popup.visible = false
	get_tree().paused = false 
	$HelpPopup.hide() 

func _on_restart_button_pressed() -> void:
	get_tree().paused = false 
	GameManager.current_level = 1 
	GameManager.reset_level()
	get_tree().reload_current_scene() 

func _on_pause_button_pressed() -> void:
	get_tree().paused = !get_tree().paused 

func _on_help_button_pressed() -> void:
	$HelpPopup.show() 
	print("Controls: WASD to Move. E to Pick Up / Drop Items near target containers.")



func _on_music_slider_value_changed(value: float) -> void:
	var master_bus = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(master_bus, linear_to_db(value))
	AudioServer.set_bus_mute(master_bus, value == 0)


func _on_sfx_slider_value_changed(value: float) -> void:
	var sfx_bus = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(value))
