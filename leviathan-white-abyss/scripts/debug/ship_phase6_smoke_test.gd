extends Node

const SAILING_SCENE := preload("res://scenes/sailing/sailing.tscn")

var _failures: Array[String] = []
var _critical_hook_seen: StringName
var _disabled_hook_seen: StringName
var _ship_sunk_seen: bool = false


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var sailing_scene: Node2D = SAILING_SCENE.instantiate()
	add_child(sailing_scene)
	await get_tree().process_frame

	ShipManager.ship_section_critical.connect(_on_section_critical)
	ShipManager.ship_section_disabled.connect(_on_section_disabled)
	ShipManager.ship_sunk.connect(_on_ship_sunk)
	ShipManager.reset_ship()
	await get_tree().process_frame

	var expected_ids := [
		"hull",
		"mast",
		"deck",
		"harpoon_platform",
		"cannons",
		"lower_hold",
	]
	var sections := ShipManager.get_sections()
	_check(sections.size() == 6, "six ship sections loaded")
	for section_id: String in expected_ids:
		_check(sections.has(section_id), "section '%s' loaded" % section_id)
		if not sections.has(section_id):
			continue
		var section: Dictionary = sections[section_id]
		for field: String in [
			"max_health",
			"current_health",
			"critical_threshold",
			"repair_cost",
			"damage_state",
			"critical_behavior_hook",
			"disabled_behavior_hook",
		]:
			_check(section.has(field), "%s has %s" % [section_id, field])

	var hull_before := float(ShipManager.get_section(&"hull")["current_health"])
	var applied := ShipManager.damage_section(&"hull", 25.0)
	_check(is_equal_approx(applied, 25.0), "hull damage applied")
	_check(
		ShipManager.get_section(&"hull")["damage_state"] == "damaged",
		"hull entered damaged state"
	)

	GameState.inventory = {"wood": 0, "rope": 0}
	_check(
		not ShipManager.repair_section(&"hull", 25.0, true),
		"repair rejects missing resources"
	)
	GameState.inventory = {"wood": 5, "rope": 1}
	_check(
		ShipManager.repair_section(&"hull", 25.0, true),
		"repair consumes configured resources"
	)
	_check(
		is_equal_approx(
			float(ShipManager.get_section(&"hull")["current_health"]),
			hull_before
		),
		"hull repaired to maximum"
	)

	var mast := ShipManager.get_section(&"mast")
	ShipManager.damage_section(
		&"mast",
		float(mast["max_health"]) - float(mast["critical_threshold"])
	)
	_check(
		ShipManager.get_section(&"mast")["damage_state"] == "critical",
		"mast entered critical state"
	)
	_check(
		_critical_hook_seen == &"reduced_sailing_speed",
		"critical behavior hook emitted"
	)
	_check(
		ShipManager.get_active_behavior_hooks().get("mast", "")
			== "reduced_sailing_speed",
		"critical mast hook exposed"
	)

	ShipManager.damage_section(&"mast", 999.0)
	_check(
		ShipManager.get_section(&"mast")["damage_state"] == "disabled",
		"mast entered disabled state"
	)
	_check(not ShipManager.is_section_operational(&"mast"), "disabled mast inoperable")
	_check(_disabled_hook_seen == &"mast_disabled", "disabled behavior hook emitted")
	_check(
		ShipManager.get_active_behavior_hooks().get("mast", "")
			== "mast_disabled",
		"disabled mast hook exposed"
	)
	var ship: SailingShip = sailing_scene.get_node("PlayerShip")
	_check(
		is_equal_approx(ship.propulsion_efficiency, 0.2),
		"disabled mast reduces propulsion"
	)
	var mast_label: Label = sailing_scene.get_node(
		"Interface/SailingHUD/ShipSystems/ShipStatusPanel/Margin/VBox/Grid/MastSectionLabel"
	)
	_check(mast_label.text.contains("disabled"), "disabled state visible in HUD")
	var behavior_status_label: Label = sailing_scene.get_node(
		"Interface/SailingHUD/ShipSystems/ShipStatusPanel/Margin/VBox/ShipStatusLabel"
	)
	await get_tree().process_frame
	_check(
		behavior_status_label.text.contains("mast_disabled"),
		"active behavior hook visible in HUD"
	)

	var deck_before := float(ShipManager.get_section(&"deck")["current_health"])
	_check(ShipManager.add_status(&"fire", &"deck"), "fire status added")
	_check(
		"fire" in ShipManager.get_section(&"deck")["status_effects"],
		"fire attached to deck section"
	)
	ShipManager.advance_status_effects(1.1)
	_check(
		float(ShipManager.get_section(&"deck")["current_health"]) < deck_before,
		"fire applies periodic damage"
	)
	_check(
		ShipManager.add_status(&"flooding", &"lower_hold"),
		"flooding status added"
	)
	_check(
		ShipManager.get_active_statuses().has("flooding"),
		"flooding persisted in active status snapshot"
	)

	var status_label: Label = sailing_scene.get_node(
		"Interface/SailingHUD/ShipSystems/ShipStatusPanel/Margin/VBox/ShipStatusLabel"
	)
	await get_tree().process_frame
	_check(status_label.text.contains("fire"), "fire visible in HUD")
	_check(status_label.text.contains("flooding"), "flooding visible in HUD")

	ShipManager.clear_statuses()
	_check(ShipManager.get_active_statuses().is_empty(), "statuses cleared")
	_check(
		GameState.ship_state.get("sections", {}).size() == 6,
		"GameState ship snapshot synchronized"
	)

	ShipManager.damage_section(&"hull", 999.0)
	_check(_ship_sunk_seen, "destroyed hull emits ship_sunk")
	_check(
		ShipManager.get_active_behavior_hooks().get("hull", "") == "ship_sunk",
		"destroyed hull hook exposed"
	)

	if _failures.is_empty():
		print("SHIP_PHASE6_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return

	for failure in _failures:
		push_error("SHIP_PHASE6_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _on_section_critical(
	_section_id: StringName,
	behavior_hook: StringName
) -> void:
	_critical_hook_seen = behavior_hook


func _on_section_disabled(
	_section_id: StringName,
	behavior_hook: StringName
) -> void:
	_disabled_hook_seen = behavior_hook


func _on_ship_sunk() -> void:
	_ship_sunk_seen = true


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
