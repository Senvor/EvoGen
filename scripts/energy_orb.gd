class_name EnergyOrb
extends Area2D

signal collected(orb: EnergyOrb)

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		collected.emit(self)
