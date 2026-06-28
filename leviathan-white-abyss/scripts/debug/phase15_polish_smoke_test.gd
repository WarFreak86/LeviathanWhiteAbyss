extends Node

const SAILING_SCENE := preload("res://scenes/sailing/sailing.tscn")
const DECK_SCENE := preload("res://scenes/deck/deck.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var original_debug_mode := GameState.debug_mode
	GameState.debug_mode = false
	GameState.clear_voyage_failure()
	GameState.story_flags.clear()
	GameState.defeated_bosses.clear()
	GameState.inventory = {"coin": 100, "food": 5, "medicine": 2}
	ShipManager.reset_ship()
	CrewManager.reset_crew()

	var sailing := SAILING_SCENE.instantiate()
	add_child(sailing)
	await get_tree().process_frame
	var sailing_instructions: Label = sailing.get_node(
		"Interface/SailingHUD/ControlsPanel/HBox/Instructions"
	)
	_check(
		not sailing_instructions.text.contains("F7"),
		"release Sailing instructions hide debug keys"
	)
	var ship_debug: VBoxContainer = sailing.get_node(
		"Interface/SailingHUD/ShipSystems/DebugPanel/Margin/ShipDebugControls"
	)
	_check(
		not ship_debug.is_visible_in_tree(),
		"release ship debug controls stay hidden"
	)
	_check(
		not sailing.get_node(
			"Interface/SailingHUD/ShipSystems/DebugPanel"
		).visible,
		"release ship debug panel does not cover the playfield"
	)
	sailing.queue_free()
	await get_tree().process_frame

	var deck := DECK_SCENE.instantiate()
	add_child(deck)
	await get_tree().process_frame
	var deck_instructions: Label = deck.get_node(
		"Interface/DeckHUD/ControlsPanel/HBox/Controls"
	)
	_check(
		not deck_instructions.text.contains("F6"),
		"release Deck instructions hide debug keys"
	)
	var captain: CaptainController = deck.get_node("Captain")
	_check(
		captain.animation_controller.animated_sprite.offset
			== Vector2(-64, -150),
		"captain boots retain the normalized idle baseline"
	)
	deck.queue_free()
	await get_tree().process_frame

	GameState.debug_mode = original_debug_mode
	if _failures.is_empty():
		print("PHASE15_POLISH_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure: String in _failures:
		push_error("PHASE15_POLISH_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
