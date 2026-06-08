extends Node

var score: int = 0
var remaining_items: int = 4
var current_level: int = 1 

var completed_items = {
	"shirt": false,
	"book": false,
	"pizza": false,
	"toy": false
}

var level_3_cleaned = {
	"shirt": 0,
	"book": 0,
	"pizza": 0,
	"toy": 0
}

var combo_multiplier: int = 1
var combo_timer: float = 0.0
const COMBO_DURATION: float = 5.0 

func _ready():
	reset_level()
	
func _process(delta: float) -> void:
	if combo_multiplier > 1:
		combo_timer -= delta
		if combo_timer <= 0:
			reset_combo()

func reset_level() -> void:
	score = 0
	
	remaining_items = 4
	reset_combo() 
	for item in completed_items:
		completed_items[item] = false

func add_score(amount: int) -> void:
	var final_points: int = amount * combo_multiplier
	score += final_points
	combo_multiplier += 1
	combo_timer = COMBO_DURATION 

func deduct_score(amount: int) -> void:
	score = max(0, score - amount)
	reset_combo() 

func reset_combo() -> void:
	combo_multiplier = 1
	combo_timer = 0.0

func item_cleaned() -> void:
	remaining_items -= 1
	if remaining_items <= 0:
		advance_progression() 

func advance_progression() -> void:
	if current_level == 1:
		print("LEVEL 1 COMPLETED! Loading Level 2...")
		current_level = 2
		reset_level() 
		get_tree().change_scene_to_file("res://level2.tscn")
		
	elif current_level == 2:
		print("LEVEL 2 COMPLETED! Loading Level 3...")
		current_level = 3
		reset_level_3() 
		get_tree().change_scene_to_file("res://level3.tscn") 
		
	else:
		print("ALL LEVELS COMPLETED! Game Won.")
		trigger_win_condition()

func reset_level_3() -> void:
	remaining_items = 6 
	reset_combo()
	
	for item in completed_items:
		completed_items[item] = false
		
	level_3_cleaned = {
		"shirt": 0,
		"book": 0,
		"pizza": 0,
		"toy": 0
	}

func trigger_win_condition() -> void:
	print("INSPECTION PASSED!")
	
	await get_tree().create_timer(0.5).timeout
	
	get_tree().change_scene_to_file("res://victory_screen.tscn")
