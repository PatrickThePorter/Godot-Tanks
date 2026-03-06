extends Node2D

enum EChasingTankState
{
	BLANK,
	CHASING,
	FIRING
}

@export var player:Node2D
@export var tank_state:EChasingTankState = EChasingTankState.CHASING

@onready var nav_timer = $NavTimer
@onready var fire_timer = $FireTimer
@onready var tank:CharacterBody2D = $player_tank
@onready var nav_agent = $player_tank/NavigationAgent2D
@onready var muzzle = $player_tank/barrel

var direction
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventBus.find_player.connect(load_player)
	actor_setup.call_deferred()

func load_player(_player):
	player = _player
	print("loaded player")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player")
	
	chase_target(delta)
	
	if nav_agent.is_navigation_finished():
		change_state(EChasingTankState.FIRING)
	else:
		change_state(EChasingTankState.CHASING)

func chase_target(delta:float):
	direction = nav_agent.get_next_path_position() - tank.global_position
	direction = direction.normalized()
	
	var angle_diff = wrapf(direction.angle() - tank.rotation, -PI, PI)
	var new_rotation = tank.rotation + (tank.rotate_tank(angle_diff > 0) * delta)
	
	tank.rotation = new_rotation
	tank.velocity = tank.velocity.lerp(tank.move_tank(), delta)
	
	muzzle.global_rotation = new_rotation
	muzzle.rotate(deg_to_rad(90))

func actor_setup():
	await get_tree().physics_frame
	set_nav_target()

func set_nav_target():
	if player != null:
		nav_agent.target_position = player.position

func change_state(new_state:EChasingTankState) -> void:
	if (new_state != tank_state):
		tank_state = new_state


func _on_nav_timer_timeout() -> void:
	set_nav_target()


func _on_fire_timer_timeout() -> void:
	tank.fire()
