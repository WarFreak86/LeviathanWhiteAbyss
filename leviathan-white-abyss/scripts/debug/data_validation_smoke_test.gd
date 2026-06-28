extends Node

const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const DECK_SCENE := preload("res://scenes/deck/deck.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	_check_versioned_data(
		"res://data/animation/captain_animation_data.json",
		["character_id", "visual_variant", "animations"]
	)
	_check_versioned_data(
		"res://data/ship/ship_sections.json",
		["sections", "status_effects"]
	)
	_check_versioned_data(
		"res://data/ship/ship_visuals.json",
		["ship_id", "frame_width", "frame_height", "stages"]
	)
	var crew_data := _check_versioned_data(
		"res://data/crew/crew_members.json",
		["crew_members", "morale_rules"]
	)
	var crew_definitions := JSON_DATA_LOADER.index_records(
		crew_data,
		"crew_members",
		[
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
		],
		"res://data/crew/crew_members.json"
	)
	_check(crew_definitions.size() == 6, "six crew records indexed")
	var obsession_data := _check_versioned_data(
		"res://data/obsession/obsession_tiers.json",
		["tiers", "hallucinations"]
	)
	var obsession_tiers := JSON_DATA_LOADER.index_records(
		obsession_data,
		"tiers",
		[
			"id",
			"display_name",
			"minimum",
			"combat_damage_modifier",
			"harpoon_cooldown_modifier",
			"crew_morale_drain_modifier",
			"hallucination_chance",
			"mutiny_risk_modifier",
			"captain_visual_variant",
		],
		"res://data/obsession/obsession_tiers.json"
	)
	_check(obsession_tiers.size() == 5, "five obsession tiers indexed")
	var depth_data := _check_versioned_data(
		"res://data/depth/depth_tiers.json",
		["tiers"]
	)
	var depth_tiers := JSON_DATA_LOADER.index_records(
		depth_data,
		"tiers",
		[
			"id",
			"tier",
			"display_name",
			"weather_intensity_modifier",
			"encounter_danger_modifier",
			"crew_morale_drain_modifier",
			"hallucination_chance_modifier",
			"map_distortion",
			"atmosphere_color",
			"fog_opacity",
		],
		"res://data/depth/depth_tiers.json"
	)
	_check(depth_tiers.size() == 6, "six depth tiers indexed")
	var enemy_data := _check_versioned_data(
		"res://data/enemies/deck_enemies.json",
		["enemies"]
	)
	var enemy_definitions := JSON_DATA_LOADER.index_records(
		enemy_data,
		"enemies",
		["id", "name", "enemy_type", "max_health", "damage", "ship_damage"],
		"res://data/enemies/deck_enemies.json"
	)
	_check(
		enemy_definitions.has("charted_waters_boarder"),
		"charted waters boarder data indexed"
	)

	ShipManager.reset_ship()
	GameState.clear_voyage_failure()
	var deck := DECK_SCENE.instantiate()
	add_child(deck)
	await get_tree().process_frame
	var enemy: DeckEnemy = deck.get_node("DeckEnemy")
	enemy.set_physics_process(false)
	_check(
		enemy.enemy_id == &"charted_waters_boarder",
		"deck enemy uses stable data id"
	)
	_check(is_equal_approx(enemy.maximum_health, 3.0), "enemy health loaded")
	_check(is_equal_approx(enemy.captain_damage, 12.0), "enemy damage loaded")
	_check(enemy.ship_section_id == &"deck", "enemy ship target loaded")
	_check(is_equal_approx(enemy.deck_damage, 7.0), "enemy ship damage loaded")
	deck.queue_free()
	await get_tree().process_frame

	if _failures.is_empty():
		print("DATA_VALIDATION_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error("DATA_VALIDATION_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _check_versioned_data(path: String, fields: Array) -> Dictionary:
	var data := JSON_DATA_LOADER.load_versioned_object(path, 1, fields)
	_check(not data.is_empty(), "%s validates" % path)
	return data


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
