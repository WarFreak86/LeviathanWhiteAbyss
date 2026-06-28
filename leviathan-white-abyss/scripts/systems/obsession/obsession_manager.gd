extends Node

signal obsession_changed(previous_value: int, new_value: int)
signal obsession_tier_changed(
	previous_tier: StringName,
	new_tier: StringName
)
signal obsession_modifiers_changed(modifiers: Dictionary)
signal captain_obsession_visual_changed(variant_id: StringName)
signal hallucination_requested(event_id: StringName, duration: float)

const DATA_PATH := "res://data/obsession/obsession_tiers.json"
const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const DATA_SCHEMA_VERSION := 1
const MINIMUM_VALUE := 0
const MAXIMUM_VALUE := 100

var _tiers: Array[Dictionary] = []
var _hallucinations: Dictionary = {}
var _current_modifiers: Dictionary = {}


func _ready() -> void:
	GameState.new_game_started.connect(reset_obsession)
	_load_data()
	set_obsession(GameState.obsession_value, false)


func set_obsession(value: int, allow_hallucination: bool = true) -> void:
	var clamped_value := clampi(value, MINIMUM_VALUE, MAXIMUM_VALUE)
	var previous_value := GameState.obsession_value
	var previous_tier := GameState.obsession_tier
	var tier_data := _get_tier_for_value(clamped_value)
	if tier_data.is_empty():
		return

	var new_tier := StringName(tier_data["id"])
	GameState.obsession_value = clamped_value
	GameState.obsession_tier = new_tier
	if previous_tier != new_tier or _current_modifiers.is_empty():
		_apply_tier(tier_data)
	else:
		CrewManager.refresh_morale()
	if previous_value != clamped_value:
		obsession_changed.emit(previous_value, clamped_value)
	if previous_tier != new_tier:
		obsession_tier_changed.emit(previous_tier, new_tier)
		if allow_hallucination and clamped_value > previous_value:
			_request_tier_hallucination(new_tier)


func adjust_obsession(amount: int) -> void:
	set_obsession(GameState.obsession_value + amount)


func reset_obsession() -> void:
	set_obsession(MINIMUM_VALUE, false)


func get_current_modifiers() -> Dictionary:
	return _current_modifiers.duplicate(true)


func get_combat_damage_modifier() -> float:
	return float(_current_modifiers.get("combat_damage_modifier", 1.0))


func get_harpoon_cooldown_modifier() -> float:
	return float(_current_modifiers.get("harpoon_cooldown_modifier", 1.0))


func get_crew_morale_drain_modifier() -> float:
	return float(_current_modifiers.get("crew_morale_drain_modifier", 1.0))


func get_hallucination_chance() -> float:
	return float(_current_modifiers.get("hallucination_chance", 0.0))


func get_effective_hallucination_chance() -> float:
	return clampf(
		get_hallucination_chance()
		* DepthManager.get_hallucination_chance_modifier(),
		0.0,
		1.0
	)


func get_mutiny_risk_modifier() -> float:
	return float(_current_modifiers.get("mutiny_risk_modifier", 0.0))


func get_captain_visual_variant() -> StringName:
	return StringName(
		_current_modifiers.get("captain_visual_variant", "captain_act_1")
	)


func request_debug_hallucination() -> void:
	var event: Dictionary = _hallucinations.get(
		"false_whale_silhouette",
		{"duration": 0.75}
	)
	hallucination_requested.emit(
		&"false_whale_silhouette",
		float(event.get("duration", 0.75))
	)


func _load_data() -> void:
	var data := JSON_DATA_LOADER.load_versioned_object(
		DATA_PATH,
		DATA_SCHEMA_VERSION,
		["tiers", "hallucinations"]
	)
	if data.is_empty():
		return
	var indexed_tiers := JSON_DATA_LOADER.index_records(
		data,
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
		DATA_PATH
	)
	_tiers.clear()
	for tier_variant: Variant in indexed_tiers.values():
		var tier: Dictionary = tier_variant
		if _validate_tier(tier):
			_tiers.append(tier.duplicate(true))
	_tiers.sort_custom(
		func(first: Dictionary, second: Dictionary) -> bool:
			return int(first["minimum"]) < int(second["minimum"])
	)
	_hallucinations = JSON_DATA_LOADER.index_records(
		data,
		"hallucinations",
		["id", "minimum_tier", "duration"],
		DATA_PATH
	)


func _validate_tier(tier: Dictionary) -> bool:
	var minimum := int(tier["minimum"])
	if minimum < MINIMUM_VALUE or minimum > MAXIMUM_VALUE:
		push_error("Obsession tier '%s' has an invalid minimum." % tier["id"])
		return false
	for modifier: String in [
		"combat_damage_modifier",
		"harpoon_cooldown_modifier",
		"crew_morale_drain_modifier",
	]:
		if float(tier[modifier]) <= 0.0:
			push_error("Obsession tier '%s' has invalid %s." % [tier["id"], modifier])
			return false
	for normalized: String in ["hallucination_chance", "mutiny_risk_modifier"]:
		tier[normalized] = clampf(float(tier[normalized]), 0.0, 1.0)
	return true


func _get_tier_for_value(value: int) -> Dictionary:
	var selected: Dictionary = {}
	for tier: Dictionary in _tiers:
		if value < int(tier["minimum"]):
			break
		selected = tier
	return selected


func _apply_tier(tier: Dictionary) -> void:
	_current_modifiers = tier.duplicate(true)
	var variant := StringName(tier["captain_visual_variant"])
	GameState.captain_visual_variant = variant
	CrewManager.set_obsession_pressure(
		get_crew_morale_drain_modifier(),
		get_mutiny_risk_modifier()
	)
	obsession_modifiers_changed.emit(get_current_modifiers())
	captain_obsession_visual_changed.emit(variant)


func _request_tier_hallucination(tier_id: StringName) -> void:
	var event: Dictionary = _hallucinations.get("false_whale_silhouette", {})
	if event.is_empty():
		return
	if _tier_rank(tier_id) < _tier_rank(StringName(event["minimum_tier"])):
		return
	hallucination_requested.emit(
		&"false_whale_silhouette",
		float(event["duration"])
	)


func _tier_rank(tier_id: StringName) -> int:
	for index: int in range(_tiers.size()):
		if StringName(_tiers[index]["id"]) == tier_id:
			return index
	return -1
