extends Control

@onready var continue_button: Button = %ContinueButton
@onready var options_button: Button = %OptionsButton
@onready var save_status_label: Label = %SaveStatusLabel


func _ready() -> void:
	continue_button.disabled = not SaveManager.has_save()
	continue_button.tooltip_text = (
		"Resume the saved voyage."
		if SaveManager.has_save()
		else "No saved voyage exists."
	)
	options_button.disabled = true
	options_button.tooltip_text = "Options arrive after the playable foundation is established."


func _on_new_game_pressed() -> void:
	GameState.start_new_game()


func _on_continue_pressed() -> void:
	if not SaveManager.load_game(true):
		save_status_label.text = SaveManager.last_error_message
		save_status_label.show()
		continue_button.disabled = not SaveManager.has_save()


func _on_quit_pressed() -> void:
	get_tree().quit()
