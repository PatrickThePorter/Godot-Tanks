extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventBus.player_death.connect(show_death)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func show_death():
	print("died")
	$AnimationPlayer.play("womp_womp")
