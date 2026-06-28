extends Node

signal depth_changed(previous_value: int, new_value: int)
signal depth_tier_changed(previous_tier: int, new_tier: int)
signal depth_modifiers_changed(modifiers: Dictionary)
signal reality_distortion_changed(intensity: float)

const DATA_PATH := "res://data/depth/depth_tiers.json"
const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const DATA_SCHEMA_VERSION := 1
const MINIMUM_TIER := 0
const MAXIMUM_TIER := 5

var _tiers: Dictionary = {}
var _current_modifiers: Dictionary = {}


func _ready() -> void:
	GameState.new_game_started.connect(reset_depth)
	_load_data()
	set_depth_tier(GameState.depth_tier)


func set_depth_tier(tier: int) -> void:
	var clamped_tier := clampi(tier, MINIMUM_TIER, MAXIMUM_TIER)
	if not _tiers.has(clamped_tier):
		return
	var previous_tier := GameState.depth_tier
	var previous_value := GameState.depth_value
	var new_value := roundi(
		float(clamped_tier) / float(MAXIMUM_TIER) * 100.0
	)
	GameState.depth_tier = clamped_tier
	GameState.depth_value = new_value
	if previous_tier != clamped_tier or _current_modifiers.is_empty():
		_apply_tier(_tiers[clamped_tier])
	else:
		CrewManager.refresh_morale()
	if previous_value != new_value:
		depth_changed.emit(previous_value, new_value)
	if previous_tier != clamped_tier:
		depth_tier_changed.emit(previous_tier, clamped_tier)


func adjust_depth_tier(amount: int) -> void:
	set_depth_tier(GameState.depth_tier + amount)


func reset_depth() -> void:
	set_depth_tier(MINIMUM_TIER)


func get_current_modifiers() -> Dictionary:
	return _current_modifiers.duplicate(true)


func get_tier_id() -> StringName:
	return StringName(_current_modifiers.get("id", "charted_waters"))


func get_display_name() -> String:
	return String(_current_modifiers.get("display_name", "Charted Waters"))


func get_weather_intensity_modifier() -> float:
	return float(_current_modifiers.get("weather_intensity_modifier", 1.0))


func get_encounter_danger_modifier() -> float:
	return float(_current_modifiers.get("encounter_danger_modifier", 1.0))


func get_crew_morale_drain_modifier() -> float:
	return float(_current_modifiers.get("crew_morale_drain_modifier", 1.0))


func get_hallucination_chance_modifier() -> float:
	return float(_current_modifiers.get("hallucination_chance_modifier", 1.0))


func get_map_distortion() -> float:
	return float(_current_modifiers.get("map_distortion", 0.0))


func get_atmosphere_color() -> Color:
	return Color.from_string(
		String(_current_modifiers.get("atmosphere_color", "#ffffff")),
		Color.WHITE
	)


func get_fog_opacity() -> float:
	return float(_current_modifiers.get("fog_opacity", 0.0))


func _load_data() -> void:
	var data := JSON_DATA_LOADER.load_versioned_object(
		DATA_PATH,
		DATA_SCHEMA_VERSION,
		["tiers"]
	)
	if data.is_empty():
		return
	var tiers_variant: Variant = data["tiers"]
	if typeof(tiers_variant) != TYPE_ARRAY:
		push_error("%s.tiers must be an array." % DATA_PATH)
		return
	_tiers.clear()
	for tier_variant: Variant in tiers_variant:
		if typeof(tier_variant) != TYPE_DICTIONARY:
			continue
		var tier: Dictionary = tier_variant
		if not _validate_tier(tier):
			continue
		_tiers[int(tier["tier"])] = tier.duplicate(true)
	for tier_index: int in range(MINIMUM_TIER, MAXIMUM_TIER + 1):
		if not _tiers.has(tier_index):
			push_error("Depth data is missing tier %d." % tier_index)


func _validate_tier(tier: Dictionary) -> bool:
	if not JSON_DATA_LOADER.validate_required_fields(
		tier,
		[
			"tier",
			"id",
			"display_name",
			"weather_intensity_modifier",
			"encounter_danger_modifier",
			"crew_morale_drain_modifier",
			"hallucination_chance_modifier",
			"map_distortion",
			"atmosphere_color",
			"fog_opacity",
		],
		"%s.tiers" % DATA_PATH
	):
		return false
	var tier_index := int(tier["tier"])
	if tier_index < MINIMUM_TIER or tier_index > MAXIMUM_TIER:
		push_error("Depth tier %d is outside the supported range." % tier_index)
		return false
	for modifier: String in [
		"weather_intensity_modifier",
		"encounter_danger_modifier",
		"crew_morale_drain_modifier",
		"hallucination_chance_modifier",
	]:
		if float(tier[modifier]) <= 0.0:
			push_error("Depth tier %d has invalid %s." % [tier_index, modifier])
			return false
	tier["map_distortion"] = clampf(float(tier["map_distortion"]), 0.0, 1.0)
	tier["fog_opacity"] = clampf(float(tier["fog_opacity"]), 0.0, 1.0)
	return true


func _apply_tier(tier: Dictionary) -> void:
	_current_modifiers = tier.duplicate(true)
	CrewManager.set_depth_pressure(get_crew_morale_drain_modifier())
	depth_modifiers_changed.emit(get_current_modifiers())
	reality_distortion_changed.emit(get_map_distortion())
