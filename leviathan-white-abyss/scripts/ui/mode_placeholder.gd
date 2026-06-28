extends Control

@export var mode_id: StringName
@export var heading: String = "Placeholder"
@export_multiline var description: String = "This mode is reserved for a later phase."
@export var primary_label: String = ""
@export var primary_state: StringName
@export_file("*.tscn") var primary_scene: String = ""
@export var secondary_label: String = "Main Menu"
@export var secondary_state: StringName = &"main_menu"
@export_file("*.tscn") var secondary_scene: String = GameState.MAIN_MENU_SCENE

@onready var heading_label: Label = %HeadingLabel
@onready var description_label: Label = %DescriptionLabel
@onready var state_label: Label = %StateLabel
@onready var primary_button: Button = %PrimaryButton
@onready var secondary_button: Button = %SecondaryButton


func _ready() -> void:
	heading_label.text = heading
	description_label.text = description
	state_label.text = "Prototype shell  •  %s  •  %s" % [
		GameState.current_region,
		GameState.voyage_state,
	]
	primary_button.text = primary_label
	primary_button.visible = not primary_scene.is_empty()
	secondary_button.text = secondary_label
	primary_button.pressed.connect(_on_primary_pressed)
	secondary_button.pressed.connect(_on_secondary_pressed)


func _on_primary_pressed() -> void:
	GameState.change_voyage_state(primary_state, primary_scene)


func _on_secondary_pressed() -> void:
	GameState.change_voyage_state(secondary_state, secondary_scene)
