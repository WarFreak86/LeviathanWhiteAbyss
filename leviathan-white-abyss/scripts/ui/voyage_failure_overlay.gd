class_name VoyageFailureOverlay
extends CanvasLayer

@onready var curtain: Control = %FailureCurtain
@onready var heading_label: Label = %FailureHeading
@onready var message_label: Label = %FailureMessage


func _ready() -> void:
	GameState.voyage_failed.connect(_on_voyage_failed)
	GameState.voyage_failure_cleared.connect(_on_failure_cleared)
	curtain.visible = false
	if GameState.voyage_failure_active:
		_on_voyage_failed(
			GameState.voyage_failure_id,
			GameState.voyage_failure_message
		)


func is_showing_failure() -> bool:
	return curtain.visible


func _on_voyage_failed(failure_id: StringName, message: String) -> void:
	heading_label.text = (
		"THE LEVIATHAN IS LOST"
		if failure_id == &"ship_sunk"
		else "THE CAPTAIN HAS FALLEN"
	)
	message_label.text = message
	curtain.visible = true


func _on_failure_cleared() -> void:
	curtain.visible = false


func _on_return_to_main_menu_pressed() -> void:
	GameState.return_to_main_menu()
