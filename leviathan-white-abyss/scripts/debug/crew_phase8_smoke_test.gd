extends Node

const SAILING_SCENE := preload("res://scenes/sailing/sailing.tscn")
const DECK_SCENE := preload("res://scenes/deck/deck.tscn")

var _failures: Array[String] = []
var _death_signal_seen: StringName = &""


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	CrewManager.crew_member_died.connect(_on_crew_member_died)
	_reset_context()

	var roster := CrewManager.get_roster()
	_check(roster.size() == 6, "six-person vertical-slice roster loaded")
	_check(CrewManager.get_active_crew_count() == 6, "all crew begin active")
	for member: Dictionary in roster:
		for field: String in [
			"id",
			"name",
			"role",
			"health",
			"morale",
			"loyalty",
			"fear_resistance",
			"skill_level",
			"injury_state",
			"status",
		]:
			_check(member.has(field), "%s has %s" % [member.get("id", "?"), field])
		_check(
			String(member["role"]) in CrewManager.VALID_ROLES,
			"%s has a valid role" % member["id"]
		)
	_check(GameState.crew_roster.size() == 6, "roster synchronizes to GameState")
	_check(CrewManager.morale_state == &"steady", "healthy crew begin steady")

	var baseline := CrewManager.overall_morale
	ShipManager.damage_section(&"mast", 999.0)
	_check(CrewManager.overall_morale < baseline, "ship damage lowers morale")

	_reset_context()
	baseline = CrewManager.overall_morale
	GameState.inventory = {"food": 0, "medicine": 0}
	CrewManager.refresh_morale()
	_check(CrewManager.overall_morale < baseline, "low supplies lower morale")

	_reset_context()
	baseline = CrewManager.overall_morale
	GameState.obsession_value = 100
	CrewManager.refresh_morale()
	_check(CrewManager.overall_morale < baseline, "high Obsession lowers morale")

	_reset_context()
	baseline = CrewManager.overall_morale
	GameState.depth_tier = 4
	CrewManager.refresh_morale()
	_check(CrewManager.overall_morale < baseline, "high Depth lowers morale")

	_reset_context()
	baseline = CrewManager.overall_morale
	_check(
		CrewManager.set_member_injury(&"deckhand_orr", &"wounded"),
		"crew injury accepted"
	)
	_check(CrewManager.overall_morale < baseline, "crew injury lowers morale")
	var active_before := CrewManager.get_active_crew_count()
	_check(
		CrewManager.damage_member(&"deckhand_finch", 100.0),
		"lethal crew damage accepted"
	)
	_check(_death_signal_seen == &"deckhand_finch", "crew death signal emitted")
	_check(
		CrewManager.get_active_crew_count() == active_before - 1,
		"dead crew leave active count"
	)

	_reset_context()
	for expected: Dictionary in [
		{"value": 80.0, "state": &"steady"},
		{"value": 60.0, "state": &"nervous"},
		{"value": 40.0, "state": &"afraid"},
		{"value": 20.0, "state": &"broken"},
		{"value": 5.0, "state": &"mutinous"},
	]:
		_set_all_morale(float(expected["value"]))
		_check(
			CrewManager.morale_state == expected["state"],
			"%s morale state reached" % expected["state"]
		)
	_check(
		CrewManager.set_member_morale(&"first_mate_harrow", 150.0),
		"individual morale adjustment accepted"
	)
	_check(
		is_equal_approx(
			float(CrewManager.get_member(&"first_mate_harrow")["morale"]),
			100.0
		),
		"individual morale clamps to 100"
	)

	_reset_context()
	var sailing := SAILING_SCENE.instantiate()
	add_child(sailing)
	await get_tree().process_frame
	var sailing_label: Label = sailing.get_node(
		"Interface/SailingHUD/ConditionPanel/Margin/VBox/CrewMoraleLabel"
	)
	_check(sailing_label.text.contains("Crew"), "sailing HUD shows crew morale")
	var sailing_panel: PanelContainer = sailing.get_node("CrewRosterPanel/Panel")
	_check(not sailing_panel.visible, "sailing roster begins closed")
	var roster_event := InputEventAction.new()
	roster_event.action = &"crew_roster"
	roster_event.pressed = true
	sailing.get_node("CrewRosterPanel")._unhandled_input(roster_event)
	_check(sailing_panel.visible, "crew roster action opens panel")
	_check(
		_action_has_physical_key(&"crew_roster", KEY_R),
		"R maps to crew roster"
	)
	sailing.queue_free()
	await get_tree().process_frame

	var deck := DECK_SCENE.instantiate()
	add_child(deck)
	await get_tree().process_frame
	var enemy: DeckEnemy = deck.get_node("DeckEnemy")
	enemy.set_physics_process(false)
	var deck_label: Label = deck.get_node(
		"Interface/DeckHUD/StatusPanel/VBox/CrewMoraleLabel"
	)
	_check(deck_label.text.contains("CREW"), "deck HUD shows crew morale")
	var roster_label: Label = deck.get_node(
		"CrewRosterPanel/Panel/Margin/VBox/RosterLabel"
	)
	_check(roster_label.text.contains("Elias Harrow"), "roster UI lists crew")
	deck.queue_free()
	await get_tree().process_frame

	_reset_context()
	if _failures.is_empty():
		print("CREW_PHASE8_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error("CREW_PHASE8_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _reset_context() -> void:
	GameState.inventory.clear()
	GameState.obsession_value = 0
	GameState.depth_tier = 0
	ShipManager.reset_ship()
	CrewManager.reset_crew()


func _set_all_morale(value: float) -> void:
	for member: Dictionary in CrewManager.get_roster():
		CrewManager.set_member_morale(StringName(member["id"]), value)


func _on_crew_member_died(crew_id: StringName) -> void:
	_death_signal_seen = crew_id


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)


func _action_has_physical_key(action: StringName, keycode: Key) -> bool:
	for event: InputEvent in InputMap.action_get_events(action):
		if (
			event is InputEventKey
			and (event as InputEventKey).physical_keycode == keycode
		):
			return true
	return false
