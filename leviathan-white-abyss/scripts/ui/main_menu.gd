extends Control

@onready var continue_button: Button = %ContinueButton
@onready var options_button: Button = %OptionsButton


func _ready() -> void:
	continue_button.disabled = true
	continue_button.tooltip_text = "Save and load arrives in a later vertical-slice phase."
	options_button.disabled = true
	options_button.tooltip_text = "Options arrive after the playable foundation is established."


func _on_new_game_pressed() -> void:
	GameState.start_new_game()


func _on_quit_pressed() -> void:
	get_tree().quit()
