extends Node2D

var enemies = []

func _ready() -> void:
	get_enemies()

func get_enemies():
	enemies = get_tree().get_nodes_in_group("enemies")
