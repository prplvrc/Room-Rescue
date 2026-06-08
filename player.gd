extends CharacterBody2D

@export var itempickup: AudioStream = null
@export var drop: AudioStream = null
@export var correct: AudioStream = null
@export var wrong: AudioStream = null
@export var speed: float = 200.0

var nearby_item: Area2D = null  
var held_item: Area2D = null    
var current_storage: Area2D = null  
var last_direction: String = "front"

func _physics_process(_delta: float) -> void:
	var velocity_vector = Vector2.ZERO
	if Input.is_action_pressed("move_right"):
		velocity_vector.x += 1
	if Input.is_action_pressed("move_left"):
		velocity_vector.x -= 1
	if Input.is_action_pressed("move_down"):
		velocity_vector.y += 1
	if Input.is_action_pressed("move_up"):
		velocity_vector.y -= 1
	
	if velocity_vector.length() > 0:
		velocity_vector = velocity_vector.normalized() * speed
		
	velocity = velocity_vector
	move_and_slide()
	
	update_animations(velocity_vector)

func update_animations(velocity_vector: Vector2) -> void:
	var sprite = $AnimatedSprite2D
	
	if velocity_vector.length() > 0:
		sprite.play("walk")
		
		if velocity_vector.x > 0:
			sprite.flip_h = false
			last_direction = "right"
		elif velocity_vector.x < 0:
			sprite.flip_h = true
			last_direction = "left"
		elif velocity_vector.y > 0:
			last_direction = "front"
		elif velocity_vector.y < 0:
			last_direction = "back"
			
	else:
		sprite.flip_h = false 
		
		match last_direction:
			"front":
				sprite.play("idle_front")
			"back":
				sprite.play("idle_back")
			"left":
				sprite.play("idle_left")
			"right":
				sprite.play("idle_right")

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		if held_item == null:
			if nearby_item != null:
				pickup_item(nearby_item)
		else:
			drop_item()

func pickup_item(item: Area2D) -> void:
	if item.placed:
		return

	get_node("../HUD/InteractionHint").hide()

	held_item = item
	held_item.picked = true
	
	held_item.monitoring = false
	held_item.monitorable = false

	held_item.reparent($HoldPosition)
	held_item.position = Vector2.ZERO

	nearby_item = null

	if itempickup:
		$InteractionSound.stream = itempickup
		$InteractionSound.play()

func drop_item() -> void:
	get_node("../HUD/InteractionHint").hide()

	if current_storage != null:
		if held_item.item_type == current_storage.accepted_type:

			if correct:
				$InteractionSound.stream = correct
				$InteractionSound.play()

			GameManager.completed_items[held_item.item_type] = true
			
			if GameManager.current_level == 3:
				GameManager.level_3_cleaned[held_item.item_type] += 1

			GameManager.add_score(100)
			GameManager.item_cleaned()

			var item_to_lock = held_item
			item_to_lock.placed = true
			item_to_lock.picked = false

			held_item = null
			item_to_lock.queue_free()
			return 
		else:
			print("Wrong container! Cannot place ", held_item.item_type, " here. Storage wants: ", current_storage.accepted_type)
			
			if wrong:
				$InteractionSound.stream = wrong
				$InteractionSound.play()
				
			GameManager.deduct_score(25)
			return 

	if drop:
		$InteractionSound.stream = drop
		$InteractionSound.play()
		
	var level_root = get_tree().current_scene
	
	held_item.monitoring = true
	held_item.monitorable = true
	
	held_item.reparent(level_root)
	held_item.global_position = global_position + Vector2(0, 10)
	held_item.picked = false
	held_item = null

func _on_interaction_area_entered(area: Area2D) -> void:
	if area == held_item:
		return

	if area.is_in_group("items") and not area.placed and held_item == null:
		nearby_item = area
		
		var item_name: String = area.name.to_upper().replace("2", "").replace("3", "")
		get_node("../HUD/InteractionHint").text = "[E] PICK UP " + item_name
		get_node("../HUD/InteractionHint").show()
		
	if area.is_in_group("storages") and held_item != null:
		current_storage = area
		
		if held_item.item_type == current_storage.accepted_type:
			get_node("../HUD/InteractionHint").text = "[E] PUT IN " + current_storage.name.to_upper()
		else:
			get_node("../HUD/InteractionHint").text = "WRONG CONTAINER!"
			
		get_node("../HUD/InteractionHint").show()

func _on_interaction_area_exited(area: Area2D) -> void:
	if area == nearby_item:
		nearby_item = null
		get_node("../HUD/InteractionHint").hide()
		
	if area == current_storage:
		current_storage = null
		get_node("../HUD/InteractionHint").hide()
