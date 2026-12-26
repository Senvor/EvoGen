extends CanvasLayer

@onready var name_label: Label = %NameLabel
@onready var generation_label: Label = %GenerationLabel
@onready var age_label: Label = %AgeLabel
@onready var energy_label: Label = %EnergyLabel
@onready var traits_label: Label = %TraitsLabel
@onready var site_label: Label = %SiteLabel
@onready var toast_label: Label = %ToastLabel

const DIRECTIONS := ["east", "south-east", "south", "south-west", "west", "north-west", "north", "north-east"]

var toasts: Array[String] = []

func show_character(c: Character) -> void:
	name_label.text = c.character_name
	generation_label.text = "Gen %d" % c.generation
	set_age(int(c.age))
	set_energy(c.energy)
	traits_label.text = Traits.describe(c.traits)

func set_energy(value: int) -> void:
	energy_label.text = "Energy %d / %d" % [value, Bloodline.BABY_COST]

func set_age(value: int) -> void:
	age_label.text = "Age %d" % value

# Tells the player which way the BioTech site is
func set_site_offset(offset: Vector2) -> void:
	var tiles := int(offset.length() / 48.0)
	if tiles < 6:
		site_label.text = "BioTech site: right here"
	else:
		var index := wrapi(roundi(offset.angle() / (TAU / 8)), 0, 8)
		site_label.text = "BioTech site: %d steps %s" % [tiles, DIRECTIONS[index]]

# Messages wait in line so they never cover each other
func show_toast(text: String) -> void:
	toasts.append(text)
	if not toast_label.visible:
		_play_toasts()

func _play_toasts() -> void:
	toast_label.show()
	while not toasts.is_empty():
		toast_label.text = toasts.pop_front()
		var tween := create_tween()
		tween.tween_property(toast_label, "modulate:a", 1.0, 0.2).from(0.0)
		tween.tween_interval(1.8)
		tween.tween_property(toast_label, "modulate:a", 0.0, 0.3)
		await tween.finished
	toast_label.hide()
