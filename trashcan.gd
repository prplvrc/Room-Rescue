extends Area2D

@export var accepted_type = "pizza"

func _ready() -> void:
	add_to_group("storages")
