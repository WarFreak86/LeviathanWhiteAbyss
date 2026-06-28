extends Node

const SAILING_SCENE := preload("res://scenes/sailing/sailing.tscn")
const DECK_SCENE := preload("res://scenes/deck/deck.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	await _test_ship_sunk_failure()
	await _test_captain_death_failure()
	ShipManager.reset_ship()
	GameState.clear_voyage_failure()

	if _failures.is_empty():
		print("FAILURE_PATHS_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error("FAILURE_PATHS_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _test_ship_sunk_failure() -> void:
	ShipManager.reset_ship()
	GameState.clear_voyage_failure()
	var sailing := SAILING_SCENE.instantiate()
	add_child(sailing)
	await get_tree().process_frame

	var ship: SailingShip = sailing.get_node("PlayerShip")
	var overlay := sailing.get_node("VoyageFailureOverlay")
	var hull := ShipManager.get_section(&"hull")
	ShipManager.damage_section(&"hull", float(hull["max_health"]))
	await get_tree().process_frame

	_check(GameState.voyage_failure_active, "ship sinking activates failure")
	_check(
		GameState.voyage_failure_id == &"ship_sunk",
		"ship sinking records ship_sunk reason"
	)
	_check(GameState.voyage_state == &"failure", "ship enters failure state")
	_check(not ship.is_physics_processing(), "sunk ship input and movement stop")
	_check(ship.velocity.is_zero_approx(), "sunk ship velocity clears")
	_check(overlay.is_showing_failure(), "ship failure overlay appears")

	sailing.queue_free()
	await get_tree().process_frame


func _test_captain_death_failure() -> void:
	ShipManager.reset_ship()
	GameState.clear_voyage_failure()
	var deck := DECK_SCENE.instantiate()
	add_child(deck)
	await get_tree().process_frame

	var captain: CaptainController = deck.get_node("Captain")
	var enemy: DeckEnemy = deck.get_node("DeckEnemy")
	var overlay := deck.get_node("VoyageFailureOverlay")
	var return_button: Button = deck.get_node(
		"Interface/DeckHUD/ControlsPanel/HBox/ReturnButton"
	)
	enemy.set_physics_process(false)
	for _attack in range(20):
		if captain.is_dead():
			break
		enemy.perform_attack()
	await get_tree().process_frame

	_check(captain.is_dead(), "deck enemy reduces captain to zero health")
	_check(
		captain.animation_controller.current_animation
			== CaptainAnimationController.DEATH,
		"captain uses death animation state"
	)
	_check(GameState.voyage_failure_active, "captain death activates failure")
	_check(
		GameState.voyage_failure_id == &"captain_dead",
		"captain death records captain_dead reason"
	)
	_check(GameState.voyage_state == &"failure", "captain enters failure state")
	_check(
		not captain.is_physics_processing(),
		"captain control stops after death"
	)
	_check(not enemy.is_physics_processing(), "deck enemy stops after failure")
	_check(return_button.disabled, "normal deck exit is disabled")
	_check(overlay.is_showing_failure(), "captain failure overlay appears")

	deck.queue_free()
	await get_tree().process_frame


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
