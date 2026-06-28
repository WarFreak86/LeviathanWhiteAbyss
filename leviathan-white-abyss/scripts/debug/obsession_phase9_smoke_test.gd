extends Node

const SAILING_SCENE := preload("res://scenes/sailing/sailing.tscn")
const DECK_SCENE := preload("res://scenes/deck/deck.tscn")

var _failures: Array[String] = []
var _tier_signal_count: int = 0
var _hallucination_seen: bool = false


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	ObsessionManager.obsession_tier_changed.connect(_on_tier_changed)
	ObsessionManager.hallucination_requested.connect(_on_hallucination)
	ObsessionManager.reset_obsession()
	CrewManager.reset_crew()

	_check(GameState.obsession_value == 0, "Obsession starts at zero")
	_check(GameState.obsession_tier == &"rational", "Obsession starts rational")
	_check(
		is_equal_approx(ObsessionManager.get_combat_damage_modifier(), 1.0),
		"rational damage modifier"
	)

	var thresholds := [
		{"value": 0, "tier": &"rational"},
		{"value": 19, "tier": &"rational"},
		{"value": 20, "tier": &"focused"},
		{"value": 39, "tier": &"focused"},
		{"value": 40, "tier": &"fevered"},
		{"value": 59, "tier": &"fevered"},
		{"value": 60, "tier": &"possessed"},
		{"value": 84, "tier": &"possessed"},
		{"value": 85, "tier": &"ahab"},
		{"value": 100, "tier": &"ahab"},
	]
	for threshold: Dictionary in thresholds:
		ObsessionManager.set_obsession(int(threshold["value"]), false)
		_check(
			GameState.obsession_tier == threshold["tier"],
			"%d maps to %s" % [threshold["value"], threshold["tier"]]
		)

	ObsessionManager.set_obsession(-20, false)
	_check(GameState.obsession_value == 0, "Obsession clamps at zero")
	ObsessionManager.set_obsession(120, false)
	_check(GameState.obsession_value == 100, "Obsession clamps at 100")

	ObsessionManager.set_obsession(20, false)
	var tier_signals_before := _tier_signal_count
	ObsessionManager.set_obsession(25, false)
	_check(
		_tier_signal_count == tier_signals_before,
		"tier signal does not repeat within tier"
	)

	ObsessionManager.set_obsession(0, false)
	var baseline_morale := CrewManager.overall_morale
	var baseline_mutiny := CrewManager.mutiny_risk
	ObsessionManager.set_obsession(85, false)
	_check(
		ObsessionManager.get_combat_damage_modifier() > 1.0,
		"high Obsession raises combat damage hook"
	)
	_check(
		ObsessionManager.get_harpoon_cooldown_modifier() < 1.0,
		"high Obsession lowers harpoon cooldown hook"
	)
	_check(
		ObsessionManager.get_hallucination_chance() > 0.0,
		"high Obsession raises hallucination chance"
	)
	_check(
		CrewManager.overall_morale < baseline_morale,
		"high Obsession applies crew morale pressure"
	)
	_check(
		CrewManager.mutiny_risk > baseline_mutiny,
		"high Obsession applies mutiny risk"
	)
	_check(
		GameState.captain_visual_variant == &"captain_obsession_ahab",
		"Ahab captain visual hook applied"
	)

	var deck := DECK_SCENE.instantiate()
	add_child(deck)
	await get_tree().process_frame
	var captain: CaptainController = deck.get_node("Captain")
	_check(
		captain.get_modified_harpoon_damage() > captain.harpoon_damage,
		"captain consumes combat damage modifier"
	)
	var deck_label: Label = deck.get_node(
		"Interface/DeckHUD/StatusPanel/VBox/ObsessionLabel"
	)
	_check(deck_label.text.contains("AHAB"), "Deck HUD shows current tier")
	deck.queue_free()
	await get_tree().process_frame

	ObsessionManager.set_obsession(0, false)
	var sailing := SAILING_SCENE.instantiate()
	add_child(sailing)
	await get_tree().process_frame
	var overlay: CanvasLayer = sailing.get_node("ObsessionOverlay")
	var increase_event := InputEventAction.new()
	increase_event.action = &"debug_obsession_increase"
	increase_event.pressed = true
	overlay._unhandled_input(increase_event)
	_check(GameState.obsession_value == 10, "debug increase control works")
	var decrease_event := InputEventAction.new()
	decrease_event.action = &"debug_obsession_decrease"
	decrease_event.pressed = true
	overlay._unhandled_input(decrease_event)
	_check(GameState.obsession_value == 0, "debug decrease control works")
	_check(
		_action_has_physical_key(&"debug_obsession_decrease", KEY_BRACKETLEFT),
		"left bracket maps to Obsession decrease"
	)
	_check(
		_action_has_physical_key(&"debug_obsession_increase", KEY_BRACKETRIGHT),
		"right bracket maps to Obsession increase"
	)

	_hallucination_seen = false
	ObsessionManager.set_obsession(39, false)
	ObsessionManager.set_obsession(40)
	await get_tree().process_frame
	var hallucination: Control = sailing.get_node(
		"ObsessionOverlay/Hallucination"
	)
	_check(_hallucination_seen, "Fevered tier requests hallucination")
	_check(hallucination.visible, "false whale hallucination becomes visible")
	var sailing_label: Label = sailing.get_node(
		"Interface/SailingHUD/ConditionPanel/Margin/VBox/ObsessionLabel"
	)
	_check(sailing_label.text.contains("fevered"), "Sailing HUD updates tier")
	sailing.queue_free()
	await get_tree().process_frame

	ObsessionManager.reset_obsession()
	if _failures.is_empty():
		print("OBSESSION_PHASE9_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error("OBSESSION_PHASE9_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _on_tier_changed(_previous: StringName, _current: StringName) -> void:
	_tier_signal_count += 1


func _on_hallucination(_event_id: StringName, _duration: float) -> void:
	_hallucination_seen = true


func _action_has_physical_key(action: StringName, keycode: Key) -> bool:
	for event: InputEvent in InputMap.action_get_events(action):
		if (
			event is InputEventKey
			and (event as InputEventKey).physical_keycode == keycode
		):
			return true
	return false


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
