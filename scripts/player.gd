class_name Player
extends CharacterBody2D

var character: Character
const speed = 200
var can_move: bool = true
var last_direction: Vector2 = Vector2.RIGHT

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func _physics_process(_delta: float) -> void:
	process_movement()
	process_animation()
	move_and_slide()

func process_movement() -> void:
	var direction := Vector2.ZERO
	if can_move:
		direction = Input.get_vector("Left", "Right", "Up", "Down")

	if direction != Vector2.ZERO:
		velocity = direction * speed * (1.0 + Traits.bonus(character, "speed"))
		last_direction = direction
	else:
		velocity = Vector2.ZERO

func process_animation() -> void:
	if velocity != Vector2.ZERO:
		play_animation("run", last_direction)
	else:
		play_animation("idle", last_direction)

func play_animation(prefix: String, dir: Vector2) -> void:
	if dir.x != 0:
		animated_sprite_2d.flip_h = dir.x < 0
		animated_sprite_2d.play(prefix + "_right")
	elif dir.y < 0:
		animated_sprite_2d.play(prefix + "_up")
	elif dir.y > 0:
		animated_sprite_2d.play(prefix + "_down")
