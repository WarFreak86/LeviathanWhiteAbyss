extends Node

signal game_saved(path: String, reason: StringName)
signal game_loaded(path: String)
signal save_failed(error_id: StringName, message: String)
signal load_failed(error_id: StringName, message: String)

const SAVE_VERSION := 1
const DEFAULT_SAVE_PATH := "user://leviathan_vertical_slice_save.json"
const REQUIRED_ROOT_FIELDS := [
	"save_version",
	"timestamp",
	"reason",
	"game_state",
	"ship_state",
	"crew_roster",
	"inventory",
	"story_flags",
	"defeated_bosses",
	"save_metadata",
	"current_scene",
	"accepted_hunt",
]

var save_path: String = DEFAULT_SAVE_PATH
var last_error_id: StringName = &""
var last_error_message: String = ""


func has_save() -> bool:
	_recover_interrupted_save()
	return FileAccess.file_exists(save_path)


func save_game(
	reason: StringName = &"manual",
	require_port: bool = false
) -> bool:
	if require_port and GameState.voyage_state != &"port":
		return _save_error(
			&"port_only",
			"Manual saving is only available in New Bedford."
		)
	var timestamp := Time.get_datetime_string_from_system(true, true)
	var metadata := GameState.save_metadata.duplicate(true)
	metadata["save_version"] = SAVE_VERSION
	metadata["timestamp"] = timestamp
	metadata["reason"] = String(reason)
	GameState.save_metadata = metadata
	var snapshot := _build_snapshot(reason, timestamp)
	var json_text := JSON.stringify(snapshot, "\t")
	if not _write_atomic(json_text):
		return false
	_clear_error()
	game_saved.emit(save_path, reason)
	return true


func load_game(change_scene: bool = true) -> bool:
	_recover_interrupted_save()
	var snapshot := _read_snapshot()
	if snapshot.is_empty():
		return false
	if not _apply_snapshot(snapshot):
		return false
	_clear_error()
	game_loaded.emit(save_path)
	if change_scene:
		var scene_path := String(snapshot["current_scene"])
		var error := get_tree().change_scene_to_file(scene_path)
		if error != OK:
			return _load_error(
				&"scene_load_failed",
				"Save restored, but scene '%s' could not load." % scene_path
			)
	return true


func autosave_before_boss(boss_id: StringName) -> bool:
	GameState.save_metadata["boss_checkpoint"] = String(boss_id)
	return save_game(StringName("before_boss_%s" % boss_id))


func autosave_after_boss(boss_id: StringName) -> bool:
	GameState.save_metadata["boss_checkpoint"] = String(boss_id)
	return save_game(StringName("after_boss_%s" % boss_id))


func delete_save() -> bool:
	var absolute_path := ProjectSettings.globalize_path(save_path)
	var succeeded := true
	for candidate: String in [
		absolute_path,
		absolute_path + ".tmp",
		absolute_path + ".bak",
	]:
		if FileAccess.file_exists(candidate):
			succeeded = (
				DirAccess.remove_absolute(candidate) == OK
				and succeeded
			)
	return succeeded


func set_save_path_for_testing(path: String) -> bool:
	if not OS.is_debug_build() or not path.begins_with("user://"):
		return false
	save_path = path
	return true


func reset_save_path() -> void:
	save_path = DEFAULT_SAVE_PATH


func _build_snapshot(reason: StringName, timestamp: String) -> Dictionary:
	return {
		"save_version": SAVE_VERSION,
		"timestamp": timestamp,
		"reason": String(reason),
		"game_state": {
			"current_act": GameState.current_act,
			"current_region": String(GameState.current_region),
			"voyage_state": String(GameState.voyage_state),
			"obsession_value": GameState.obsession_value,
			"obsession_tier": String(GameState.obsession_tier),
			"depth_value": GameState.depth_value,
			"depth_tier": GameState.depth_tier,
			"captain_visual_variant": String(
				GameState.captain_visual_variant
			),
		},
		"ship_state": GameState.ship_state.duplicate(true),
		"crew_roster": GameState.crew_roster.duplicate(true),
		"inventory": GameState.inventory.duplicate(true),
		"story_flags": GameState.story_flags.duplicate(true),
		"defeated_bosses": _string_name_array_to_strings(
			GameState.defeated_bosses
		),
		"save_metadata": GameState.save_metadata.duplicate(true),
		"current_scene": _scene_for_voyage_state(GameState.voyage_state),
		"accepted_hunt": String(
			GameState.story_flags.get("active_hunt", "")
		),
	}


func _read_snapshot() -> Dictionary:
	if not FileAccess.file_exists(save_path):
		_load_error(&"missing_save", "No saved voyage exists.")
		return {}
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		_load_error(&"read_failed", "The save file could not be opened.")
		return {}
	var json_text := file.get_as_text()
	file.close()
	var parser := JSON.new()
	var parse_error := parser.parse(json_text)
	if parse_error != OK or typeof(parser.data) != TYPE_DICTIONARY:
		_load_error(&"corrupt_save", "The save file is not valid JSON data.")
		return {}
	var snapshot: Dictionary = parser.data
	if not _validate_snapshot(snapshot):
		return {}
	return snapshot


func _recover_interrupted_save() -> bool:
	var absolute_path := ProjectSettings.globalize_path(save_path)
	var temporary_path := absolute_path + ".tmp"
	var backup_path := absolute_path + ".bak"
	if FileAccess.file_exists(absolute_path):
		if FileAccess.file_exists(temporary_path):
			DirAccess.remove_absolute(temporary_path)
		return true
	if (
		FileAccess.file_exists(backup_path)
		and _is_valid_snapshot_file(backup_path)
	):
		var backup_error := DirAccess.rename_absolute(
			backup_path,
			absolute_path
		)
		if backup_error == OK:
			if FileAccess.file_exists(temporary_path):
				DirAccess.remove_absolute(temporary_path)
			return true
	if (
		FileAccess.file_exists(temporary_path)
		and _is_valid_snapshot_file(temporary_path)
	):
		return DirAccess.rename_absolute(
			temporary_path,
			absolute_path
		) == OK
	return false


func _is_valid_snapshot_file(absolute_path: String) -> bool:
	var file := FileAccess.open(absolute_path, FileAccess.READ)
	if file == null:
		return false
	var parser := JSON.new()
	var parse_error := parser.parse(file.get_as_text())
	file.close()
	if parse_error != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return false
	var snapshot: Dictionary = parser.data
	for field: String in REQUIRED_ROOT_FIELDS:
		if not snapshot.has(field):
			return false
	return int(snapshot.get("save_version", -1)) == SAVE_VERSION


func _validate_snapshot(snapshot: Dictionary) -> bool:
	for field: String in REQUIRED_ROOT_FIELDS:
		if not snapshot.has(field):
			return _load_error(
				&"invalid_save",
				"Save data is missing required field '%s'." % field
			)
	var version := int(snapshot["save_version"])
	if version < SAVE_VERSION:
		return _load_error(
			&"old_save_version",
			"Save version %d is older than supported version %d." % [
				version,
				SAVE_VERSION,
			]
		)
	if version > SAVE_VERSION:
		return _load_error(
			&"future_save_version",
			"Save version %d is newer than supported version %d." % [
				version,
				SAVE_VERSION,
			]
		)
	for dictionary_field: String in [
		"game_state",
		"ship_state",
		"inventory",
		"story_flags",
		"save_metadata",
	]:
		if typeof(snapshot[dictionary_field]) != TYPE_DICTIONARY:
			return _load_error(
				&"invalid_save",
				"Save field '%s' must be an object." % dictionary_field
			)
	if (
		typeof(snapshot["crew_roster"]) != TYPE_ARRAY
		or typeof(snapshot["defeated_bosses"]) != TYPE_ARRAY
	):
		return _load_error(
			&"invalid_save",
			"Save roster and defeated boss fields must be arrays."
		)
	var game_state: Dictionary = snapshot["game_state"]
	for field: String in [
		"current_act",
		"current_region",
		"voyage_state",
		"obsession_value",
		"obsession_tier",
		"depth_value",
		"depth_tier",
		"captain_visual_variant",
	]:
		if not game_state.has(field):
			return _load_error(
				&"invalid_save",
				"Saved game state is missing '%s'." % field
			)
	var expected_scene := _scene_for_voyage_state(
		StringName(game_state["voyage_state"])
	)
	if String(game_state["voyage_state"]) not in [
		"port",
		"sailing",
		"deck",
		"main_menu",
	]:
		return _load_error(
			&"invalid_scene",
			"The save contains an unsupported voyage state."
		)
	if String(snapshot["current_scene"]) != expected_scene:
		return _load_error(
			&"invalid_scene",
			"The save references an invalid scene for its voyage state."
		)
	var nested_error := _nested_snapshot_error(snapshot)
	if not nested_error.is_empty():
		return _load_error(&"invalid_save", nested_error)
	return true


func _nested_snapshot_error(snapshot: Dictionary) -> String:
	var ship: Dictionary = snapshot["ship_state"]
	for field: String in ["sections", "active_statuses", "installed_upgrades"]:
		if not ship.has(field):
			return "Saved ship state is missing '%s'." % field
	if (
		typeof(ship["sections"]) != TYPE_DICTIONARY
		or typeof(ship["active_statuses"]) != TYPE_DICTIONARY
		or typeof(ship["installed_upgrades"]) != TYPE_ARRAY
	):
		return "Saved ship collections have invalid types."
	var known_sections := [
		"hull",
		"mast",
		"deck",
		"harpoon_platform",
		"cannons",
		"lower_hold",
	]
	var sections: Dictionary = ship["sections"]
	for section_id_variant: Variant in sections:
		var section_id := String(section_id_variant)
		var section_variant: Variant = sections[section_id_variant]
		if section_id not in known_sections:
			return "Saved ship state contains unknown section '%s'." % section_id
		if typeof(section_variant) != TYPE_DICTIONARY:
			return "Saved ship section '%s' must be an object." % section_id
		var section: Dictionary = section_variant
		for field: String in [
			"current_health",
			"max_health",
			"status_effects",
		]:
			if not section.has(field):
				return "Saved ship section '%s' is missing '%s'." % [
					section_id,
					field,
				]
		if typeof(section["status_effects"]) != TYPE_ARRAY:
			return "Saved ship section '%s' has invalid statuses." % section_id
	var active_statuses: Dictionary = ship["active_statuses"]
	for status_id_variant: Variant in active_statuses:
		var status_id := String(status_id_variant)
		var status_variant: Variant = active_statuses[status_id_variant]
		if status_id not in ["fire", "flooding"]:
			return "Saved ship state contains unknown status '%s'." % status_id
		if typeof(status_variant) != TYPE_DICTIONARY:
			return "Saved ship status '%s' must be an object." % status_id
		var status: Dictionary = status_variant
		if not status.has("section_id") or not status.has("intensity"):
			return "Saved ship status '%s' is incomplete." % status_id
		if String(status["section_id"]) not in known_sections:
			return "Saved ship status '%s' targets an unknown section." % status_id
	for upgrade_variant: Variant in ship["installed_upgrades"]:
		if typeof(upgrade_variant) != TYPE_STRING:
			return "Saved ship upgrade IDs must be strings."

	var crew_required := [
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
	]
	for member_variant: Variant in snapshot["crew_roster"]:
		if typeof(member_variant) != TYPE_DICTIONARY:
			return "Saved crew records must be objects."
		var member: Dictionary = member_variant
		for field: String in crew_required:
			if not member.has(field):
				return "Saved crew record is missing '%s'." % field
		if String(member["role"]) not in CrewManager.VALID_ROLES:
			return "Saved crew member '%s' has an invalid role." % member["id"]
		if String(member["injury_state"]) not in CrewManager.VALID_INJURIES:
			return "Saved crew member '%s' has an invalid injury." % member["id"]
		if String(member["status"]) not in CrewManager.VALID_STATUSES:
			return "Saved crew member '%s' has an invalid status." % member["id"]
	for boss_id_variant: Variant in snapshot["defeated_bosses"]:
		if typeof(boss_id_variant) != TYPE_STRING:
			return "Saved defeated boss IDs must be strings."
	return ""


func _apply_snapshot(snapshot: Dictionary) -> bool:
	var state: Dictionary = snapshot["game_state"]
	GameState.clear_voyage_failure()
	GameState.current_act = maxi(int(state["current_act"]), 1)
	GameState.current_region = StringName(state["current_region"])
	GameState.voyage_state = StringName(state["voyage_state"])
	GameState.inventory = (snapshot["inventory"] as Dictionary).duplicate(true)
	GameState.story_flags = (
		snapshot["story_flags"] as Dictionary
	).duplicate(true)
	var accepted_hunt := String(snapshot.get("accepted_hunt", ""))
	if not accepted_hunt.is_empty():
		GameState.story_flags["active_hunt"] = accepted_hunt
		GameState.story_flags["blackfin_hunt_accepted"] = (
			accepted_hunt == "blackfin_saint"
		)
	GameState.save_metadata = (
		snapshot["save_metadata"] as Dictionary
	).duplicate(true)
	GameState.defeated_bosses.clear()
	for boss_id_variant: Variant in snapshot["defeated_bosses"]:
		GameState.defeated_bosses.append(StringName(boss_id_variant))
	ShipManager.restore_from_snapshot(snapshot["ship_state"])
	CrewManager.restore_from_snapshot(snapshot["crew_roster"])
	ObsessionManager.set_obsession(int(state["obsession_value"]), false)
	DepthManager.set_depth_tier(int(state["depth_tier"]))
	GameState.depth_value = clampi(int(state["depth_value"]), 0, 100)
	GameState.captain_visual_variant = StringName(
		state["captain_visual_variant"]
	)
	return true


func _scene_for_voyage_state(voyage_state: StringName) -> String:
	match voyage_state:
		&"port":
			return GameState.PORT_SCENE
		&"sailing":
			return GameState.SAILING_SCENE
		&"deck":
			return GameState.DECK_SCENE
		&"main_menu":
			return GameState.MAIN_MENU_SCENE
		_:
			return GameState.PORT_SCENE


func _write_atomic(contents: String) -> bool:
	_recover_interrupted_save()
	var absolute_path := ProjectSettings.globalize_path(save_path)
	var temporary_path := absolute_path + ".tmp"
	var backup_path := absolute_path + ".bak"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return _save_error(&"write_failed", "The temporary save could not open.")
	file.store_string(contents)
	file.flush()
	file.close()
	if FileAccess.file_exists(backup_path):
		DirAccess.remove_absolute(backup_path)
	if FileAccess.file_exists(absolute_path):
		var backup_error := DirAccess.rename_absolute(
			absolute_path,
			backup_path
		)
		if backup_error != OK:
			DirAccess.remove_absolute(temporary_path)
			return _save_error(
				&"backup_failed",
				"The previous save could not be protected."
			)
	var replace_error := DirAccess.rename_absolute(temporary_path, absolute_path)
	if replace_error != OK:
		if FileAccess.file_exists(backup_path):
			DirAccess.rename_absolute(backup_path, absolute_path)
		return _save_error(&"replace_failed", "The new save could not be installed.")
	if FileAccess.file_exists(backup_path):
		DirAccess.remove_absolute(backup_path)
	return true


func _string_name_array_to_strings(values: Array[StringName]) -> Array[String]:
	var result: Array[String] = []
	for value: StringName in values:
		result.append(String(value))
	return result


func _clear_error() -> void:
	last_error_id = &""
	last_error_message = ""


func _save_error(error_id: StringName, message: String) -> bool:
	last_error_id = error_id
	last_error_message = message
	save_failed.emit(error_id, message)
	return false


func _load_error(error_id: StringName, message: String) -> bool:
	last_error_id = error_id
	last_error_message = message
	load_failed.emit(error_id, message)
	return false
