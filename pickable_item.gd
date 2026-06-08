extends Area2D

@export var item_type: String = ""

var picked: bool = false
var placed: bool = false
var is_inside_storage: bool = false

func _ready():
	add_to_group("items")
	print(name, " added to items group")

func _process(_delta: float) -> void:
	if placed:
		$CollisionShape2D.disabled = true
	else:
		$CollisionShape2D.disabled = false
