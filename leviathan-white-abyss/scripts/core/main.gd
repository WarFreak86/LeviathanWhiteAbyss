extends Node


func _ready() -> void:
	call_deferred("_open_main_menu")


func _open_main_menu() -> void:
	GameState.return_to_main_menu()
