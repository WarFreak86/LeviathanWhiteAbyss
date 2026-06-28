extends Node2D

@onready var captain: CaptainController = %Captain
@onready var enemy: DeckEnemy = %DeckEnemy
@onready var return_button: Button = %ReturnButton


func _ready() -> void:
	GameState.set_voyage_context(&"deck")
	ShipManager.ensure_initialized()
	captain.captain_died.connect(_on_captain_died)
	ShipManager.ship_sunk.connect(_on_ship_sunk)


func _on_return_to_sailing_pressed() -> void:
	GameState.change_voyage_state(&"sailing", GameState.SAILING_SCENE)


func _unhandled_input(event: InputEvent) -> void:
	if not GameState.debug_mode:
		return
	if event is InputEventKey and (event as InputEventKey).echo:
		return
	if event.is_action_pressed("debug_damage_deck"):
		ShipManager.damage_section(&"deck", 25.0)


func _on_captain_died() -> void:
	_enter_failure(
		&"captain_dead",
		"The captain has fallen on the deck. "
		+ "This is temporary vertical-slice failure handling."
	)


func _on_ship_sunk() -> void:
	_enter_failure(
		&"ship_sunk",
		"The Leviathan has gone beneath the waves. "
		+ "This is temporary vertical-slice failure handling."
	)


func _enter_failure(failure_id: StringName, message: String) -> void:
	captain.velocity = Vector2.ZERO
	captain.set_physics_process(false)
	enemy.velocity = Vector2.ZERO
	enemy.set_physics_process(false)
	return_button.disabled = true
	GameState.begin_voyage_failure(failure_id, message)
