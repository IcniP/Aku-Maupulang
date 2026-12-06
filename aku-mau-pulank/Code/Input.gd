class_name Player
extends CharacterBody2D

@export var speed: float = 55.0
@export var animated_sprite: AnimatedSprite2D
@export var footstep_sound: AudioStream = preload("res://Assets/audio/footstep.mp3")
@export var footstep_interval: float = 0.36
@export var footstep_volume_db: float = -4.0

var facing_direction := Vector2i.DOWN
var _footstep_player: AudioStreamPlayer
var _footstep_timer: float = 0.0

func _ready() -> void:
	_footstep_player = AudioStreamPlayer.new()
	_footstep_player.name = "FootstepAudio"
	_footstep_player.bus = GameManager.BUS_SFX
	_footstep_player.stream = footstep_sound
	_footstep_player.volume_db = footstep_volume_db
	add_child(_footstep_player)

func _physics_process(delta: float) -> void:
	var input_direction := Input.get_vector("left", "right", "top", "bottom")
	velocity = input_direction * speed
	move_and_slide()
	update_animation(input_direction)
	_update_footstep(input_direction, delta)

func _update_footstep(input_direction: Vector2, delta: float) -> void:
	if _footstep_player == null or footstep_sound == null:
		return
	var moving := input_direction != Vector2.ZERO and get_real_velocity().length() > 4.0
	if moving:
		_footstep_timer -= delta
		if _footstep_timer <= 0.0:
			_footstep_player.pitch_scale = randf_range(0.93, 1.07)
			_footstep_player.play()
			_footstep_timer = footstep_interval
	else:
		_footstep_timer = 0.0

func update_animation(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		animated_sprite.flip_h = facing_direction == Vector2i.LEFT
		match facing_direction:
			Vector2i.RIGHT, Vector2i.LEFT: animated_sprite.play("IdleRight")
			Vector2i.UP: animated_sprite.play("IdleUp")
			Vector2i.DOWN: animated_sprite.play("IdleDown")
		return

	if abs(direction.x) > abs(direction.y):
		facing_direction = Vector2i.RIGHT if direction.x > 0 else Vector2i.LEFT
		animated_sprite.flip_h = facing_direction == Vector2i.LEFT
		animated_sprite.play("WalkRight")
	else:
		facing_direction = Vector2i.DOWN if direction.y > 0 else Vector2i.UP
		animated_sprite.flip_h = false
		animated_sprite.play("WalkDown" if direction.y > 0 else "WalkUp")
