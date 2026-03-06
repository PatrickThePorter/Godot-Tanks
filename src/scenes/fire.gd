extends Node2D

@onready var boom = $output/CPUParticles2D

@export var bullet_speed = 500
@export var bullet:PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	pass

func fire(is_player_bullet:bool = false):
	var b = bullet.instantiate()
	b.position = $output.global_position
	b.rotation = $output.global_rotation
	if is_player_bullet:
		b.add_to_group("player_bullet")
	else:
		b.add_to_group("enemy_bullet")
	get_tree().current_scene.add_child(b)
	boom.emitting = true
	boom.one_shot = true


func _on_cpu_particles_2d_finished() -> void:
	boom.emitting = false
	boom.one_shot = false

func get_animator() -> AnimationPlayer:
	return $barrel_sprite/barrel_sprite_animator
