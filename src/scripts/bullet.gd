extends CharacterBody2D

@onready var bullet_timer = $Timer
@onready var hurtbox = $hurtbox

@export var bullet_speed = 500
@export var bullet_lifetime = 7
@export var bullet_collisions = 1

func _ready():
	velocity = Vector2(bullet_speed, 0).rotated(rotation + deg_to_rad(-90))

func _physics_process(delta: float) -> void:
	var collision:KinematicCollision2D = move_and_collide(velocity*delta)
	if collision and bullet_collisions > 0:
		reflect_bullet(collision)
	elif collision and bullet_collisions <= 0:
		self.queue_free()

func reflect_bullet(collision:KinematicCollision2D):
	var reflect = collision.get_remainder().bounce(collision.get_normal())
	velocity = velocity.bounce(collision.get_normal())
	move_and_collide(reflect)
	rotation = atan2(velocity.y, velocity.x)
	rotate(deg_to_rad(90))
	print(bullet_collisions)
	bullet_collisions -= 1
	if collision.get_collider().has_method("hit"):
		collision.get_collider().hit()

func _on_timer_timeout() -> void:
	self.queue_free()
