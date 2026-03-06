class_name Tank
extends CharacterBody2D

enum ETankType
{
	BLANK,
	PLAYER,
	STANDSTILL,
	MOVING
}

@onready var barrel = $barrel
@onready var bullet_timer = $bullet_cooldown_timer
@onready var death_screen = preload("res://scenes/death_screen.tscn").instantiate()

@export var speed = 20
@export var rotation_speed = 1
@export var tank_type:ETankType = ETankType.BLANK
@export var bullet_cooldown:float = 1.0

var rotation_direction = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	bullet_timer.wait_time = bullet_cooldown

func get_input():
	rotation_direction = Input.get_axis("rotate_left", "rotate_right")
	if (rotation_direction == 0):
		velocity = Input.get_axis("back", "forward") * move_tank()
	else:
		velocity = Vector2.ZERO;
	
	if (Input.is_action_just_pressed("fire")):
		fire()
	

func fire():
	if (bullet_timer.time_left <= 0.0 and barrel.get_animator().is_playing() == false):
		barrel.fire(tank_type == ETankType.PLAYER)
		bullet_timer.start()
		barrel.get_animator().play("kick_back")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if tank_type == ETankType.PLAYER:
		handle_input()
	rotation += rotate_tank() * delta * rotation_direction
	move_and_slide()

func handle_input():
	barrel.look_at(get_global_mouse_position())
	barrel.rotate(deg_to_rad(90))
	get_input()

func move_tank(forward:bool = true) -> Vector2:
	if forward:
		return transform.x * speed
	else:
		return -transform.x * speed

func rotate_tank(left:bool = true) -> float:
	if left:
		return rotation_speed
	else:
		return -rotation_speed

func get_muzzle():
	return $barrel

func die():
	if tank_type == ETankType.PLAYER:
		EventBus.player_death.emit()
	self.queue_free()


func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy_bullet") and tank_type == ETankType.PLAYER:
		die()
		body.queue_free()
