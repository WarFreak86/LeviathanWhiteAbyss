extends Node2D

@onready var captain: CaptainController = %Captain
@onready var enemy: DeckEnemy = %DeckEnemy


func _ready() -> void:
	GameState.set_voyage_context(&"deck")
	ShipManager.ensure_initialized()


func _on_return_to_sailing_pressed() -> void:
	GameState.change_voyage_state(&"sailing", GameState.SAILING_SCENE)


func _unhandled_key_input(event: InputEvent) -> void:
	if not GameState.debug_mode or not event.is_pressed() or event.is_echo():
		return
	if event.physical_keycode == KEY_F6:
		ShipManager.damage_section(&"deck", 25.0)
