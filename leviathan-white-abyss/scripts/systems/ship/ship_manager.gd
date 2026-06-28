extends Node

signal ship_section_damaged(section_id: StringName, amount: float)
signal ship_section_repaired(section_id: StringName, amount: float)
signal ship_section_state_changed(
	section_id: StringName,
	previous_state: StringName,
	new_state: StringName
)
signal ship_section_critical(section_id: StringName, behavior_hook: StringName)
signal ship_section_disabled(section_id: StringName, behavior_hook: StringName)
signal ship_status_added(status_id: StringName, section_id: StringName)
signal ship_status_removed(status_id: StringName, section_id: StringName)
signal ship_snapshot_changed(snapshot: Dictionary)
signal ship_upgrade_installed(upgrade_id: StringName)
signal ship_sunk

const DATA_PATH := "res://data/ship/ship_sections.json"
const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const DATA_SCHEMA_VERSION := 1

var sections: Dictionary = {}
var active_statuses: Dictionary = {}
var status_definitions: Dictionary = {}
var installed_upgrades: Array[StringName] = []


func _ready() -> void:
	GameState.new_game_started.connect(reset_ship)
	ensure_initialized()


func _process(delta: float) -> void:
	if (
		active_statuses.is_empty()
		or GameState.voyage_state not in [&"sailing", &"deck"]
	):
		return
	advance_status_effects(delta)


func advance_status_effects(delta: float) -> void:
	if delta <= 0.0:
		return
	for status_id_variant: Variant in active_statuses.keys():
		var status_id := String(status_id_variant)
		var active: Dictionary = active_statuses[status_id].duplicate(true)
		var definition: Dictionary = status_definitions.get(status_id, {})
		var interval := maxf(float(definition.get("tick_interval", 1.0)), 0.1)
		active["elapsed"] = float(active.get("elapsed", 0.0)) + delta
		if float(active["elapsed"]) >= interval:
			var ticks := int(floor(float(active["elapsed"]) / interval))
			active["elapsed"] = float(active["elapsed"]) - ticks * interval
			var damage := (
				float(definition.get("damage_per_tick", 0.0))
				* float(active.get("intensity", 1.0))
				* ticks
			)
			damage_section(StringName(active.get("section_id", "hull")), damage)
		active_statuses[status_id] = active


func ensure_initialized() -> void:
	if sections.is_empty():
		_load_definitions(true)
	elif GameState.ship_state.is_empty():
		_sync_snapshot()


func reset_ship() -> void:
	sections.clear()
	active_statuses.clear()
	status_definitions.clear()
	installed_upgrades.clear()
	_load_definitions(false)


func damage_section(section_id: StringName, amount: float) -> float:
	var key := String(section_id)
	if amount <= 0.0 or not sections.has(key):
		return 0.0

	var section: Dictionary = sections[key]
	var previous_health := float(section["current_health"])
	var previous_state := StringName(section["damage_state"])
	section["current_health"] = clampf(
		previous_health - amount,
		0.0,
		float(section["max_health"])
	)
	_update_damage_state(section)
	sections[key] = section
	var applied_damage := previous_health - float(section["current_health"])
	if applied_damage <= 0.0:
		return 0.0

	ship_section_damaged.emit(section_id, applied_damage)
	_emit_state_hooks(section_id, section, previous_state)
	_sync_snapshot()
	return applied_damage


func repair_section(
	section_id: StringName,
	amount: float,
	consume_resources: bool = false
) -> bool:
	var key := String(section_id)
	if amount <= 0.0 or not sections.has(key):
		return false

	var section: Dictionary = sections[key]
	var previous_health := float(section["current_health"])
	if is_equal_approx(previous_health, float(section["max_health"])):
		return false
	if consume_resources and not _consume_repair_cost(section):
		return false

	var previous_state := StringName(section["damage_state"])
	section["current_health"] = clampf(
		previous_health + amount,
		0.0,
		float(section["max_health"])
	)
	_update_damage_state(section)
	sections[key] = section
	ship_section_repaired.emit(
		section_id,
		float(section["current_health"]) - previous_health
	)
	_emit_state_hooks(section_id, section, previous_state)
	_sync_snapshot()
	return true


func add_status(
	status_id: StringName,
	section_id: StringName,
	intensity: float = 1.0
) -> bool:
	var status_key := String(status_id)
	var section_key := String(section_id)
	if not status_definitions.has(status_key) or not sections.has(section_key):
		return false

	if active_statuses.has(status_key):
		var previous_section := StringName(
			active_statuses[status_key].get("section_id", section_key)
		)
		_remove_status_from_section(status_id, previous_section)

	active_statuses[status_key] = {
		"section_id": section_key,
		"intensity": clampf(intensity, 0.1, 3.0),
		"elapsed": 0.0,
	}
	_add_status_to_section(status_id, section_id)
	ship_status_added.emit(status_id, section_id)
	_sync_snapshot()
	return true


func remove_status(status_id: StringName) -> bool:
	var key := String(status_id)
	if not active_statuses.has(key):
		return false
	var section_id := StringName(active_statuses[key].get("section_id", "hull"))
	active_statuses.erase(key)
	_remove_status_from_section(status_id, section_id)
	ship_status_removed.emit(status_id, section_id)
	_sync_snapshot()
	return true


func clear_statuses() -> void:
	for status_id_variant: Variant in active_statuses.keys():
		remove_status(StringName(status_id_variant))


func get_section(section_id: StringName) -> Dictionary:
	return sections.get(String(section_id), {}).duplicate(true)


func get_sections() -> Dictionary:
	return sections.duplicate(true)


func get_active_statuses() -> Dictionary:
	var result: Dictionary = {}
	for status_id_variant: Variant in active_statuses:
		var status_id := String(status_id_variant)
		var active: Dictionary = active_statuses[status_id]
		result[status_id] = {
			"section_id": active.get("section_id", "hull"),
			"intensity": active.get("intensity", 1.0),
		}
	return result


func get_active_behavior_hooks() -> Dictionary:
	var hooks: Dictionary = {}
	for section_id_variant: Variant in sections:
		var section_id := String(section_id_variant)
		var section: Dictionary = sections[section_id]
		var state := String(section.get("damage_state", "intact"))
		var hook := ""
		if state == "critical":
			hook = String(section.get("critical_behavior_hook", ""))
		elif state in ["disabled", "destroyed"]:
			hook = String(section.get("disabled_behavior_hook", ""))
		if not hook.is_empty():
			hooks[section_id] = hook
	return hooks


func is_section_operational(section_id: StringName) -> bool:
	var state := StringName(
		sections.get(String(section_id), {}).get("damage_state", "destroyed")
	)
	return state not in [&"disabled", &"destroyed"]


func install_health_upgrade(
	upgrade_id: StringName,
	section_id: StringName,
	maximum_health_bonus: float
) -> bool:
	var key := String(section_id)
	if (
		String(upgrade_id).is_empty()
		or upgrade_id in installed_upgrades
		or not sections.has(key)
		or maximum_health_bonus <= 0.0
	):
		return false
	var section: Dictionary = sections[key]
	section["max_health"] = float(section["max_health"]) + maximum_health_bonus
	section["current_health"] = float(section["current_health"]) \
		+ maximum_health_bonus
	_update_damage_state(section)
	sections[key] = section
	installed_upgrades.append(upgrade_id)
	_sync_snapshot()
	ship_upgrade_installed.emit(upgrade_id)
	return true


func has_upgrade(upgrade_id: StringName) -> bool:
	return upgrade_id in installed_upgrades


func restore_from_snapshot(snapshot: Dictionary) -> void:
	GameState.ship_state = snapshot.duplicate(true)
	sections.clear()
	active_statuses.clear()
	status_definitions.clear()
	installed_upgrades.clear()
	_load_definitions(true)


func _load_definitions(restore_snapshot: bool) -> void:
	var data := JSON_DATA_LOADER.load_versioned_object(
		DATA_PATH,
		DATA_SCHEMA_VERSION,
		["sections", "status_effects"]
	)
	if data.is_empty():
		return

	var existing_sections: Dictionary = {}
	var existing_statuses: Dictionary = {}
	if restore_snapshot:
		existing_sections = GameState.ship_state.get("sections", {})
		existing_statuses = GameState.ship_state.get("active_statuses", {})
		var saved_upgrades: Array = GameState.ship_state.get(
			"installed_upgrades",
			[]
		)
		for upgrade_variant: Variant in saved_upgrades:
			installed_upgrades.append(StringName(upgrade_variant))

	var definitions := JSON_DATA_LOADER.index_records(
		data,
		"sections",
		[
			"id",
			"display_name",
			"max_health",
			"current_health",
			"critical_threshold",
			"repair_cost",
			"damage_state",
			"status_effects",
			"zero_health_state",
			"critical_behavior_hook",
			"disabled_behavior_hook",
		],
		DATA_PATH
	)
	for section_id_variant: Variant in definitions:
		var section_id := String(section_id_variant)
		var section: Dictionary = definitions[section_id]
		var maximum := float(section["max_health"])
		var critical := float(section["critical_threshold"])
		if maximum <= 0.0 or critical < 0.0 or critical > maximum:
			push_error("Ship section '%s' has invalid health thresholds." % section_id)
			continue
		if existing_sections.has(section_id):
			var saved: Dictionary = existing_sections[section_id]
			section["max_health"] = maxf(
				float(section["max_health"]),
				float(saved.get("max_health", section["max_health"]))
			)
			section["current_health"] = clampf(
				float(saved.get("current_health", section["max_health"])),
				0.0,
				float(section["max_health"])
			)
			section["status_effects"] = saved.get("status_effects", []).duplicate()
		_update_damage_state(section)
		sections[section_id] = section

	var statuses_variant: Variant = data.get("status_effects", {})
	if typeof(statuses_variant) != TYPE_DICTIONARY:
		push_error("%s.status_effects must be an object." % DATA_PATH)
		status_definitions = {}
	else:
		status_definitions = statuses_variant.duplicate(true)
	for status_id_variant: Variant in status_definitions.keys():
		var status_id := String(status_id_variant)
		var definition_variant: Variant = status_definitions[status_id]
		if typeof(definition_variant) != TYPE_DICTIONARY:
			push_error("%s.status_effects.%s must be an object." % [DATA_PATH, status_id])
			status_definitions.erase(status_id)
			continue
		var definition: Dictionary = definition_variant
		if not JSON_DATA_LOADER.validate_required_fields(
			definition,
			["display_name", "tick_interval", "damage_per_tick"],
			"%s.status_effects.%s" % [DATA_PATH, status_id]
		):
			status_definitions.erase(status_id)
	for status_id_variant: Variant in existing_statuses:
		var status_id := String(status_id_variant)
		if status_definitions.has(status_id):
			var saved_status: Dictionary = existing_statuses[status_id]
			active_statuses[status_id] = {
				"section_id": saved_status.get("section_id", "hull"),
				"intensity": saved_status.get("intensity", 1.0),
				"elapsed": 0.0,
			}
	_sync_snapshot()


func _update_damage_state(section: Dictionary) -> void:
	var current := float(section["current_health"])
	var maximum := float(section["max_health"])
	var critical := float(section["critical_threshold"])
	if current <= 0.0:
		section["damage_state"] = section.get("zero_health_state", "destroyed")
	elif current <= critical:
		section["damage_state"] = "critical"
	elif current < maximum:
		section["damage_state"] = "damaged"
	else:
		section["damage_state"] = "intact"


func _emit_state_hooks(
	section_id: StringName,
	section: Dictionary,
	previous_state: StringName
) -> void:
	var new_state := StringName(section["damage_state"])
	if previous_state == new_state:
		return
	ship_section_state_changed.emit(section_id, previous_state, new_state)
	if new_state == &"critical":
		ship_section_critical.emit(
			section_id,
			StringName(section.get("critical_behavior_hook", ""))
		)
	elif new_state in [&"disabled", &"destroyed"]:
		ship_section_disabled.emit(
			section_id,
			StringName(section.get("disabled_behavior_hook", ""))
		)
		if section_id == &"hull":
			ship_sunk.emit()


func _consume_repair_cost(section: Dictionary) -> bool:
	var cost: Dictionary = section.get("repair_cost", {})
	for resource_id_variant: Variant in cost:
		var resource_id := String(resource_id_variant)
		if int(GameState.inventory.get(resource_id, 0)) < int(cost[resource_id]):
			return false
	for resource_id_variant: Variant in cost:
		var resource_id := String(resource_id_variant)
		GameState.inventory[resource_id] = (
			int(GameState.inventory.get(resource_id, 0))
			- int(cost[resource_id])
		)
	return true


func _add_status_to_section(
	status_id: StringName,
	section_id: StringName
) -> void:
	var key := String(section_id)
	var section: Dictionary = sections[key]
	var statuses: Array = section.get("status_effects", [])
	if String(status_id) not in statuses:
		statuses.append(String(status_id))
	section["status_effects"] = statuses
	sections[key] = section


func _remove_status_from_section(
	status_id: StringName,
	section_id: StringName
) -> void:
	var key := String(section_id)
	if not sections.has(key):
		return
	var section: Dictionary = sections[key]
	var statuses: Array = section.get("status_effects", [])
	statuses.erase(String(status_id))
	section["status_effects"] = statuses
	sections[key] = section


func _sync_snapshot() -> void:
	GameState.ship_state = {
		"sections": sections.duplicate(true),
		"active_statuses": get_active_statuses(),
		"installed_upgrades": installed_upgrades.duplicate(),
	}
	ship_snapshot_changed.emit(GameState.ship_state.duplicate(true))
