extends Node2D

enum EStandstillTankState
{
	BLANK,
	SEARCHING,
	FOUND_PLAYER,
	FIRING
}
@onready var tank = $CharacterBody2D
@onready var switch_timer = $rotate_switch_timer
@onready var fire_cast = $CharacterBody2D/barrel/RayCast2D

@export var tank_state:EStandstillTankState = EStandstillTankState.SEARCHING

var is_going_left = randf() > 0.5
var player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	switch_timer.wait_time = randf_range(2.5, 4.5)
	switch_timer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if player != null:
		var angle_to_player = global_position.direction_to(player.global_position).angle()
		print(angle_to_player)
	
	match (tank_state):
		EStandstillTankState.SEARCHING:
			tank.barrel.rotation += tank.rotate_tank(is_going_left) * delta
		EStandstillTankState.FOUND_PLAYER:
			search_player()
		EStandstillTankState.FIRING:
			tank.fire()
	
	if fire_cast.collide_with_bodies:
		if fire_cast.get_collider() and fire_cast.get_collider().name == "player_tank":
			switch_state(EStandstillTankState.FIRING)
		else:
			switch_state(EStandstillTankState.SEARCHING)

func switch_state(new_state:EStandstillTankState) -> void:
	if (new_state != tank_state):
		tank_state = new_state

func search_player():
	if player != null:
		pass

func _on_rotate_switch_timer_timeout() -> void:
	switch_timer.wait_time = randf_range(3.5, 4.5)
	is_going_left = !is_going_left
	print("itsa timeout")


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "player_tank" and tank_state != EStandstillTankState.FIRING:
		switch_state(EStandstillTankState.FOUND_PLAYER)
		player = body


func _on_area_2d_body_exited(body: Node2D) -> void:
	switch_state(EStandstillTankState.SEARCHING)


func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player_bullet"):
		self.queue_free()
		body.queue_free()
