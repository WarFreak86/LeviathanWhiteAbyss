extends Node

signal crew_roster_changed(roster: Array[Dictionary])
signal crew_member_changed(crew_id: StringName, member: Dictionary)
signal crew_member_injured(crew_id: StringName, injury_state: StringName)
signal crew_member_died(crew_id: StringName)
signal crew_morale_changed(value: float, state: StringName)
signal crew_morale_state_changed(
	previous_state: StringName,
	new_state: StringName
)
signal mutiny_risk_changed(value: float)

const DATA_PATH := "res://data/crew/crew_members.json"
const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const DATA_SCHEMA_VERSION := 1
const VALID_ROLES := [
	"first_mate",
	"harpooner",
	"surgeon",
	"carpenter",
	"cook",
	"navigator",
	"gunner",
	"deckhand",
]
const VALID_INJURIES := [
	"healthy",
	"wounded",
	"maimed",
	"infected",
	"dying",
	"dead",
]
const VALID_STATUSES := [
	"active",
	"resting",
	"panicked",
	"injured",
	"missing",
	"mutinous",
	"dead",
]

var roster: Array[Dictionary] = []
var overall_morale: float = 0.0
var morale_state: StringName = &"mutinous"
var mutiny_risk: float = 1.0
var _morale_rules: Dictionary = {}
var _obsession_morale_drain_modifier: float = 1.0
var _obsession_mutiny_risk_modifier: float = 0.0
var _depth_morale_drain_modifier: float = 1.0


func _ready() -> void:
	GameState.new_game_started.connect(reset_crew)
	ShipManager.ship_snapshot_changed.connect(_on_ship_snapshot_changed)
	ensure_initialized()


func ensure_initialized() -> void:
	if roster.is_empty():
		_load_definitions(not GameState.crew_roster.is_empty())
	else:
		refresh_morale()


func reset_crew() -> void:
	roster.clear()
	_morale_rules.clear()
	_load_definitions(false)


func get_roster() -> Array[Dictionary]:
	return roster.duplicate(true)


func get_member(crew_id: StringName) -> Dictionary:
	var index := _find_member_index(crew_id)
	if index < 0:
		return {}
	return roster[index].duplicate(true)


func get_active_crew_count() -> int:
	var count := 0
	for member: Dictionary in roster:
		if _is_active_member(member):
			count += 1
	return count


func add_member(member_data: Dictionary) -> bool:
	var member := member_data.duplicate(true)
	var crew_id := StringName(member.get("id", ""))
	if String(crew_id).is_empty() or _find_member_index(crew_id) >= 0:
		return false
	if not JSON_DATA_LOADER.validate_required_fields(
		member,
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
			"trauma",
			"status",
		],
		"new crew member"
	):
		return false
	if not _validate_member(member):
		return false
	roster.append(member)
	_sync_roster()
	crew_roster_changed.emit(get_roster())
	refresh_morale()
	return true


func heal_member(crew_id: StringName) -> bool:
	var index := _find_member_index(crew_id)
	if index < 0:
		return false
	var member: Dictionary = roster[index]
	if String(member["status"]) == "dead":
		return false
	if (
		is_equal_approx(float(member["health"]), 100.0)
		and String(member["injury_state"]) == "healthy"
		and String(member["status"]) != "panicked"
	):
		return false
	member["health"] = 100.0
	member["injury_state"] = "healthy"
	member["status"] = "active"
	roster[index] = member
	_commit_member_change(crew_id, member)
	return true


func panic_members(count: int) -> Array[StringName]:
	var panicked_ids: Array[StringName] = []
	if count <= 0:
		return panicked_ids
	var candidates := get_roster()
	candidates.sort_custom(
		func(first: Dictionary, second: Dictionary) -> bool:
			return float(first.get("fear_resistance", 0.0)) \
				< float(second.get("fear_resistance", 0.0))
	)
	for candidate: Dictionary in candidates:
		if panicked_ids.size() >= count:
			break
		if String(candidate.get("status", "dead")) in ["dead", "missing"]:
			continue
		var crew_id := StringName(candidate["id"])
		var index := _find_member_index(crew_id)
		if index < 0:
			continue
		var member: Dictionary = roster[index]
		member["status"] = "panicked"
		member["morale"] = maxf(float(member["morale"]) - 12.0, 0.0)
		roster[index] = member
		crew_member_changed.emit(crew_id, member.duplicate(true))
		panicked_ids.append(crew_id)
	_sync_roster()
	refresh_morale()
	return panicked_ids


func heal_all_active() -> int:
	var healed := 0
	for member: Dictionary in get_roster():
		if heal_member(StringName(member["id"])):
			healed += 1
	return healed


func restore_from_snapshot(snapshot: Array) -> void:
	GameState.crew_roster.clear()
	for member_variant: Variant in snapshot:
		if typeof(member_variant) == TYPE_DICTIONARY:
			GameState.crew_roster.append(
				(member_variant as Dictionary).duplicate(true)
			)
	roster.clear()
	_morale_rules.clear()
	_load_definitions(true)


func set_member_morale(crew_id: StringName, value: float) -> bool:
	var index := _find_member_index(crew_id)
	if index < 0:
		return false
	var member: Dictionary = roster[index]
	member["morale"] = clampf(value, 0.0, 100.0)
	roster[index] = member
	_commit_member_change(crew_id, member)
	return true


func adjust_all_morale(amount: float) -> void:
	for index: int in range(roster.size()):
		var member: Dictionary = roster[index]
		if not _is_active_member(member):
			continue
		member["morale"] = clampf(
			float(member["morale"]) + amount,
			0.0,
			100.0
		)
		roster[index] = member
		crew_member_changed.emit(
			StringName(member["id"]),
			member.duplicate(true)
		)
	_sync_roster()
	refresh_morale()


func set_obsession_pressure(
	morale_drain_modifier: float,
	mutiny_risk_modifier: float
) -> void:
	_obsession_morale_drain_modifier = maxf(morale_drain_modifier, 0.0)
	_obsession_mutiny_risk_modifier = clampf(mutiny_risk_modifier, 0.0, 1.0)
	refresh_morale()


func set_depth_pressure(morale_drain_modifier: float) -> void:
	_depth_morale_drain_modifier = maxf(morale_drain_modifier, 0.0)
	refresh_morale()


func damage_member(crew_id: StringName, amount: float) -> bool:
	var index := _find_member_index(crew_id)
	if index < 0 or amount <= 0.0:
		return false
	var member: Dictionary = roster[index]
	if String(member["status"]) == "dead":
		return false
	member["health"] = clampf(float(member["health"]) - amount, 0.0, 100.0)
	if float(member["health"]) <= 0.0:
		member["health"] = 0.0
		member["injury_state"] = "dead"
		member["status"] = "dead"
	elif String(member["injury_state"]) == "healthy":
		member["injury_state"] = "wounded"
		member["status"] = "injured"
	roster[index] = member
	var id := StringName(member["id"])
	crew_member_changed.emit(id, member.duplicate(true))
	if String(member["status"]) == "dead":
		crew_member_died.emit(id)
	else:
		crew_member_injured.emit(id, StringName(member["injury_state"]))
	_sync_roster()
	refresh_morale()
	return true


func set_member_injury(
	crew_id: StringName,
	injury_state: StringName
) -> bool:
	var injury := String(injury_state)
	if injury not in VALID_INJURIES:
		return false
	var index := _find_member_index(crew_id)
	if index < 0:
		return false
	var member: Dictionary = roster[index]
	if String(member["status"]) == "dead" and injury != "dead":
		return false
	member["injury_state"] = injury
	if injury == "dead":
		member["health"] = 0.0
		member["status"] = "dead"
	elif injury == "healthy" and String(member["status"]) in ["injured", "panicked"]:
		member["status"] = "active"
	elif injury != "healthy":
		member["status"] = "injured"
	roster[index] = member
	_commit_member_change(crew_id, member)
	if injury == "dead":
		crew_member_died.emit(crew_id)
	else:
		crew_member_injured.emit(crew_id, injury_state)
	return true


func refresh_morale() -> void:
	if roster.is_empty() or _morale_rules.is_empty():
		return
	var active_morale_total := 0.0
	var active_loyalty_total := 0.0
	var active_count := 0
	var injury_penalty := 0.0
	var injury_penalties: Dictionary = _morale_rules.get("injury_penalties", {})
	for member: Dictionary in roster:
		var injury := String(member.get("injury_state", "healthy"))
		injury_penalty += float(injury_penalties.get(injury, 0.0))
		if not _is_active_member(member):
			continue
		active_morale_total += float(member["morale"])
		active_loyalty_total += float(member["loyalty"])
		active_count += 1

	var base_morale := (
		active_morale_total / active_count
		if active_count > 0
		else 0.0
	)
	var value := clampf(
		base_morale
		- _calculate_ship_damage_penalty()
		- _calculate_supply_penalty()
		- _calculate_obsession_penalty()
		- _calculate_depth_penalty()
		- injury_penalty,
		0.0,
		100.0
	)
	var new_state := _get_morale_state(value)
	var average_loyalty := (
		active_loyalty_total / active_count
		if active_count > 0
		else 0.0
	)
	var new_mutiny_risk := clampf(
		(100.0 - value) / 100.0
		+ maxf(50.0 - average_loyalty, 0.0) / 100.0 * 0.3
		+ _obsession_mutiny_risk_modifier,
		0.0,
		1.0
	)

	var previous_state := morale_state
	var morale_changed := not is_equal_approx(overall_morale, value)
	var risk_changed := not is_equal_approx(mutiny_risk, new_mutiny_risk)
	overall_morale = value
	morale_state = new_state
	mutiny_risk = new_mutiny_risk
	if morale_changed or previous_state != morale_state:
		crew_morale_changed.emit(overall_morale, morale_state)
	if previous_state != morale_state:
		crew_morale_state_changed.emit(previous_state, morale_state)
	if risk_changed:
		mutiny_risk_changed.emit(mutiny_risk)


func _load_definitions(restore_snapshot: bool) -> void:
	var data := JSON_DATA_LOADER.load_versioned_object(
		DATA_PATH,
		DATA_SCHEMA_VERSION,
		["crew_members", "morale_rules"]
	)
	if data.is_empty():
		return
	var definitions := JSON_DATA_LOADER.index_records(
		data,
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
			"trauma",
			"status",
		],
		DATA_PATH
	)
	var saved_by_id: Dictionary = {}
	if restore_snapshot:
		for saved: Dictionary in GameState.crew_roster:
			saved_by_id[String(saved.get("id", ""))] = saved

	for crew_id_variant: Variant in definitions:
		var crew_id := String(crew_id_variant)
		var member: Dictionary = definitions[crew_id]
		if not _validate_member(member):
			continue
		if saved_by_id.has(crew_id):
			_apply_saved_values(member, saved_by_id[crew_id])
			saved_by_id.erase(crew_id)
		roster.append(member)

	for saved_variant: Variant in saved_by_id.values():
		if typeof(saved_variant) != TYPE_DICTIONARY:
			continue
		var saved_member: Dictionary = saved_variant.duplicate(true)
		if _validate_member(saved_member):
			roster.append(saved_member)

	var rules_variant: Variant = data.get("morale_rules", {})
	if typeof(rules_variant) != TYPE_DICTIONARY:
		push_error("%s.morale_rules must be an object." % DATA_PATH)
		return
	_morale_rules = rules_variant.duplicate(true)
	if not JSON_DATA_LOADER.validate_required_fields(
		_morale_rules,
		[
			"ship_damage_max_penalty",
			"tracked_supply_minimums",
			"low_supply_penalty_each",
			"obsession_max_penalty",
			"depth_penalty_per_tier",
			"injury_penalties",
			"states",
		],
		"%s.morale_rules" % DATA_PATH
	):
		_morale_rules.clear()
		return
	_sync_roster()
	crew_roster_changed.emit(get_roster())
	refresh_morale()


func _validate_member(member: Dictionary) -> bool:
	var role := String(member["role"])
	var injury := String(member["injury_state"])
	var status := String(member["status"])
	if role not in VALID_ROLES:
		push_error("Crew member '%s' has invalid role '%s'." % [member["id"], role])
		return false
	if injury not in VALID_INJURIES:
		push_error(
			"Crew member '%s' has invalid injury '%s'." % [member["id"], injury]
		)
		return false
	if status not in VALID_STATUSES:
		push_error(
			"Crew member '%s' has invalid status '%s'." % [member["id"], status]
		)
		return false
	for field: String in [
		"health",
		"morale",
		"loyalty",
		"fear_resistance",
		"trauma",
	]:
		member[field] = clampf(float(member[field]), 0.0, 100.0)
	member["skill_level"] = maxi(int(member["skill_level"]), 0)
	return true


func _apply_saved_values(member: Dictionary, saved: Dictionary) -> void:
	for field: String in [
		"health",
		"morale",
		"loyalty",
		"skill_level",
		"injury_state",
		"trauma",
		"status",
	]:
		if saved.has(field):
			member[field] = saved[field]
	_validate_member(member)


func _commit_member_change(crew_id: StringName, member: Dictionary) -> void:
	crew_member_changed.emit(crew_id, member.duplicate(true))
	_sync_roster()
	refresh_morale()


func _sync_roster() -> void:
	GameState.crew_roster = roster.duplicate(true)


func _find_member_index(crew_id: StringName) -> int:
	var key := String(crew_id)
	for index: int in range(roster.size()):
		if String(roster[index].get("id", "")) == key:
			return index
	return -1


func _is_active_member(member: Dictionary) -> bool:
	return String(member.get("status", "dead")) not in ["dead", "missing"]


func _calculate_ship_damage_penalty() -> float:
	var sections := ShipManager.get_sections()
	if sections.is_empty():
		return 0.0
	var damage_ratio_total := 0.0
	for section_variant: Variant in sections.values():
		var section: Dictionary = section_variant
		var maximum := maxf(float(section.get("max_health", 1.0)), 1.0)
		damage_ratio_total += 1.0 - float(section.get("current_health", maximum)) / maximum
	return (
		damage_ratio_total / sections.size()
		* float(_morale_rules["ship_damage_max_penalty"])
	)


func _calculate_supply_penalty() -> float:
	var minimums: Dictionary = _morale_rules.get("tracked_supply_minimums", {})
	var penalty := 0.0
	for resource_id_variant: Variant in minimums:
		var resource_id := String(resource_id_variant)
		if not GameState.inventory.has(resource_id):
			continue
		if int(GameState.inventory[resource_id]) < int(minimums[resource_id]):
			penalty += float(_morale_rules["low_supply_penalty_each"])
	return penalty


func _calculate_obsession_penalty() -> float:
	return (
		clampf(float(GameState.obsession_value) / 100.0, 0.0, 1.0)
		* float(_morale_rules["obsession_max_penalty"])
		* _obsession_morale_drain_modifier
	)


func _calculate_depth_penalty() -> float:
	return (
		maxf(float(GameState.depth_tier), 0.0)
		* float(_morale_rules["depth_penalty_per_tier"])
		* _depth_morale_drain_modifier
	)


func _get_morale_state(value: float) -> StringName:
	var states_variant: Variant = _morale_rules.get("states", [])
	if typeof(states_variant) != TYPE_ARRAY:
		return &"mutinous"
	var states: Array = states_variant.duplicate(true)
	states.sort_custom(
		func(first: Dictionary, second: Dictionary) -> bool:
			return float(first.get("minimum", 0.0)) \
				> float(second.get("minimum", 0.0))
	)
	for state_variant: Variant in states:
		if typeof(state_variant) != TYPE_DICTIONARY:
			continue
		var state: Dictionary = state_variant
		if value >= float(state.get("minimum", 0.0)):
			return StringName(state.get("id", "mutinous"))
	return &"mutinous"


func _on_ship_snapshot_changed(_snapshot: Dictionary) -> void:
	refresh_morale()
