extends Node2D

# Keeps a fixed number of energy orbs in the world. Collected orbs move to a new spot.

signal orb_collected(amount: int)

const ORB_SCENE := preload("res://scenes/energy_orb.tscn")

@export var orb_count: int = 60
@export var orb_energy: int = 10

var spots: PackedVector2Array = []

func spawn_orbs(p_spots: PackedVector2Array) -> void:
	spots = p_spots
	for i in orb_count:
		var orb: EnergyOrb = ORB_SCENE.instantiate()
		orb.position = _random_spot()
		orb.collected.connect(_on_orb_collected)
		add_child(orb)

func _random_spot() -> Vector2:
	return spots[randi() % spots.size()]

func _on_orb_collected(orb: EnergyOrb) -> void:
	orb.set_deferred("position", _random_spot())
	orb_collected.emit(orb_energy)
