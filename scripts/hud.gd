extends CanvasLayer

@onready var  name_label: Label = %NameLabel
@onready var generation_label: Label = %GenerationLabel
@onready var age_label: Label = %AgeLabel
@onready var energy_label: Label = %EnergyLabel

func show_character(c: Character) -> void:
	name_label.text = c.character_name
	generation_label.text = "Gen %d" % c.generation
	set_age(int(c.age))
	set_energy(c.energy)

func set_energy(value: int) -> void:
	energy_label.text = "Energy %d / %d" % [value, Bloodline.BABY_COST]

func set_age(value: int) -> void:
	age_label.text = "Age %d" % value
