extends Node

const SAILING_SCENE := preload("res://scenes/sailing/sailing.tscn")
const DECK_SCENE := preload("res://scenes/deck/deck.tscn")

var _failures: Array[String] = []
var _tier_signal_count: int = 0


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	DepthManager.depth_tier_changed.connect(_on_tier_changed)
	DepthManager.reset_depth()
	ObsessionManager.reset_obsession()
	CrewManager.reset_crew()

	_check(GameState.depth_tier == 0, "Depth starts at tier zero")
	_check(GameState.depth_value == 0, "Depth progress starts at zero")
	_check(
		DepthManager.get_tier_id() == &"charted_waters",
		"Depth starts in Charted Waters"
	)

	var tiers := [
		{"tier": 0, "id": &"charted_waters", "name": "Charted Waters"},
		{"tier": 1, "id": &"cold_waters", "name": "Cold Waters"},
		{"tier": 2, "id": &"island_waters", "name": "Ísland Waters"},
		{"tier": 3, "id": &"old_blood_waters", "name": "Old Blood Waters"},
		{"tier": 4, "id": &"dead_zone", "name": "Dead Zone"},
		{"tier": 5, "id": &"white_abyss", "name": "White Abyss"},
	]
	for expected: Dictionary in tiers:
		DepthManager.set_depth_tier(int(expected["tier"]))
		_check(
			DepthManager.get_tier_id() == expected["id"],
			"tier %d has stable id" % expected["tier"]
		)
		_check(
			DepthManager.get_display_name() == expected["name"],
			"tier %d has display name" % expected["tier"]
		)

	DepthManager.set_depth_tier(-1)
	_check(GameState.depth_tier == 0, "Depth clamps at tier zero")
	DepthManager.set_depth_tier(8)
	_check(GameState.depth_tier == 5, "Depth clamps at tier five")
	_check(GameState.depth_value == 100, "final tier maps to full progress")

	DepthManager.set_depth_tier(2)
	var tier_signals_before := _tier_signal_count
	DepthManager.set_depth_tier(2)
	_check(
		_tier_signal_count == tier_signals_before,
		"tier signal does not repeat within the same tier"
	)

	DepthManager.set_depth_tier(0)
	var baseline_morale := CrewManager.overall_morale
	DepthManager.set_depth_tier(5)
	_check(
		CrewManager.overall_morale < baseline_morale,
		"high Depth applies crew morale pressure"
	)
	_check(
		DepthManager.get_encounter_danger_modifier() > 1.0,
		"high Depth raises encounter danger hook"
	)
	_check(
		DepthManager.get_map_distortion() > 0.0,
		"high Depth raises map distortion hook"
	)

	ObsessionManager.set_obsession(40, false)
	DepthManager.set_depth_tier(0)
	var charted_hallucination := \
		ObsessionManager.get_effective_hallucination_chance()
	DepthManager.set_depth_tier(5)
	_check(
		ObsessionManager.get_effective_hallucination_chance()
			> charted_hallucination,
		"high Depth raises effective hallucination chance"
	)

	DepthManager.set_depth_tier(0)
	var sailing := SAILING_SCENE.instantiate()
	add_child(sailing)
	await get_tree().process_frame
	var environment: SailingEnvironment = sailing.get_node("SailingEnvironment")
	var charted_wind := environment.get_wind_force().length()
	var atmosphere: Node2D = sailing.get_node("DepthAtmosphere")
	var world_tint: CanvasModulate = atmosphere.get_node("WorldTint")
	var fog_veil: ColorRect = atmosphere.get_node("FogLayer/FogVeil")
	_check(world_tint.color.is_equal_approx(Color.WHITE), "charted palette is neutral")
	_check(is_zero_approx(fog_veil.color.a), "charted waters have no fog")

	var increase_event := InputEventAction.new()
	increase_event.action = &"debug_depth_increase"
	increase_event.pressed = true
	atmosphere._unhandled_input(increase_event)
	_check(GameState.depth_tier == 1, "debug increase control works")
	var decrease_event := InputEventAction.new()
	decrease_event.action = &"debug_depth_decrease"
	decrease_event.pressed = true
	atmosphere._unhandled_input(decrease_event)
	_check(GameState.depth_tier == 0, "debug decrease control works")
	_check(
		_action_has_physical_key(&"debug_depth_decrease", KEY_COMMA),
		"comma maps to Depth decrease"
	)
	_check(
		_action_has_physical_key(&"debug_depth_increase", KEY_PERIOD),
		"period maps to Depth increase"
	)

	DepthManager.set_depth_tier(5)
	await get_tree().process_frame
	_check(
		environment.get_wind_force().length() > charted_wind,
		"high Depth intensifies weather forces"
	)
	_check(
		not world_tint.color.is_equal_approx(Color.WHITE),
		"high Depth changes the Sailing palette"
	)
	_check(fog_veil.color.a > 0.0, "high Depth adds fog")
	var depth_label: Label = sailing.get_node(
		"Interface/SailingHUD/ConditionPanel/Margin/VBox/DepthLabel"
	)
	_check(depth_label.text.contains("White Abyss"), "Sailing HUD updates tier")
	sailing.queue_free()
	await get_tree().process_frame

	DepthManager.set_depth_tier(0)
	var charted_deck := DECK_SCENE.instantiate()
	add_child(charted_deck)
	await get_tree().process_frame
	var charted_enemy: DeckEnemy = charted_deck.get_node("DeckEnemy")
	charted_enemy.set_physics_process(false)
	var charted_enemy_health := charted_enemy.maximum_health
	charted_deck.queue_free()
	await get_tree().process_frame

	DepthManager.set_depth_tier(5)
	var abyss_deck := DECK_SCENE.instantiate()
	add_child(abyss_deck)
	await get_tree().process_frame
	var abyss_enemy: DeckEnemy = abyss_deck.get_node("DeckEnemy")
	abyss_enemy.set_physics_process(false)
	_check(
		abyss_enemy.maximum_health > charted_enemy_health,
		"Deck enemy consumes encounter danger modifier"
	)
	var deck_depth_label: Label = abyss_deck.get_node(
		"Interface/DeckHUD/StatusPanel/VBox/DepthLabel"
	)
	_check(deck_depth_label.text.contains("WHITE ABYSS"), "Deck HUD shows Depth")
	abyss_deck.queue_free()
	await get_tree().process_frame

	DepthManager.reset_depth()
	ObsessionManager.reset_obsession()
	if _failures.is_empty():
		print("DEPTH_PHASE10_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error("DEPTH_PHASE10_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _on_tier_changed(_previous: int, _current: int) -> void:
	_tier_signal_count += 1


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
