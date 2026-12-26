extends Area2D

signal interacted

var player_in_range: bool = false

@onready var prompt: Label = $Prompt

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

# Used on game over, so the site stops reacting
func disable() -> void:
	set_process_unhandled_input(false)
	prompt.hide()

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		player_in_range = true
		prompt.show()

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		player_in_range = false
		prompt.hide()

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		interacted.emit()
