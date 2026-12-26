extends CanvasLayer

# Fades in from black with a message, like opening the new character's eyes

@onready var black: ColorRect = %Black
@onready var label: Label = %Label

func play(text: String) -> void:
	label.text = text
	black.modulate.a = 1.0
	show()
	var tween := create_tween()
	tween.tween_interval(1.2)
	tween.tween_property(black, "modulate:a", 0.0, 0.8)
	tween.tween_callback(hide)
