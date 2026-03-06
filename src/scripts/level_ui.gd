extends Control

@export var enemy_killed_preface:String = "Enemies Killed: "

func set_enemy_total(enemies_left:int):
	$Label.text = enemy_killed_preface + str(enemies_left)
