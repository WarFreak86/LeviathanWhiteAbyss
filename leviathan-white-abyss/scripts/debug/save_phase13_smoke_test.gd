extends Node

const TEST_SAVE_PATH := "user://leviathan_phase13_test_save.json"
const PORT_DATA_PATH := "res://data/ports/new_bedford.json"
const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const MAIN_MENU_SCENE := preload("res://scenes/core/main_menu.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	_check(
		SaveManager.set_save_path_for_testing(TEST_SAVE_PATH),
		"isolated debug save path accepted"
	)
	SaveManager.delete_save()
	_remove_sidecar(".tmp")
	_remove_sidecar(".bak")

	_check(not SaveManager.has_save(), "test starts without save")
	_check(not SaveManager.load_game(false), "missing save fails gracefully")
	_check(
		SaveManager.last_error_id == &"missing_save",
		"missing save reports precise error"
	)

	GameState.set_voyage_context(&"sailing")
	_check(
		not SaveManager.save_game(&"manual_port", true),
		"manual save is rejected outside port"
	)
	_check(
		SaveManager.last_error_id == &"port_only",
		"port-only save reports precise error"
	)

	_prepare_saved_state()
	var saved_hull := ShipManager.get_section(&"hull")
	var saved_roster_size := CrewManager.get_roster().size()
	var saved_variant := GameState.captain_visual_variant
	_check(
		SaveManager.save_game(&"manual_port", true),
		"manual port save succeeds"
	)
	_check(SaveManager.has_save(), "save file exists")
	_check(
		not FileAccess.file_exists(TEST_SAVE_PATH + ".tmp"),
		"atomic temporary file cleaned"
	)
	_check(
		not FileAccess.file_exists(TEST_SAVE_PATH + ".bak"),
		"atomic backup file cleaned"
	)

	var valid_json := FileAccess.get_file_as_string(TEST_SAVE_PATH)
	var valid_snapshot: Dictionary = JSON.parse_string(valid_json)
	_check(int(valid_snapshot["save_version"]) == 1, "save version stored")
	_check(
		valid_snapshot["accepted_hunt"] == "blackfin_saint",
		"accepted hunt stored explicitly"
	)
	_check(
		valid_snapshot["current_scene"] == GameState.PORT_SCENE,
		"known current scene stored"
	)

	_mutate_live_state()
	_check(SaveManager.load_game(false), "valid save loads")
	_check(GameState.current_act == 1, "current act restored")
	_check(GameState.current_region == &"new_bedford", "region restored")
	_check(GameState.voyage_state == &"port", "voyage state restored")
	_check(GameState.obsession_value == 65, "Obsession restored")
	_check(GameState.obsession_tier == &"possessed", "Obsession tier restored")
	_check(GameState.depth_tier == 3, "Depth tier restored")
	_check(GameState.depth_value == 60, "Depth progress restored")
	_check(
		GameState.captain_visual_variant == saved_variant,
		"captain visual variant restored"
	)
	_check(int(GameState.inventory.get("coin", 0)) == 73, "inventory restored")
	_check(
		GameState.story_flags.get("active_hunt", "") == "blackfin_saint",
		"accepted hunt restored"
	)
	_check(
		&"charted_waters_boarder" in GameState.defeated_bosses,
		"defeated boss IDs restored"
	)
	_check(
		CrewManager.get_roster().size() == saved_roster_size,
		"crew roster size restored"
	)
	_check(
		not CrewManager.get_member(&"cook_mercer").is_empty(),
		"hired crew record restored"
	)
	_check(
		CrewManager.get_member(&"deckhand_orr")["injury_state"] == "wounded",
		"crew injury restored"
	)
	var loaded_hull := ShipManager.get_section(&"hull")
	_check(
		is_equal_approx(
			float(loaded_hull["current_health"]),
			float(saved_hull["current_health"])
		),
		"ship section health restored"
	)
	_check(
		is_equal_approx(
			float(loaded_hull["max_health"]),
			float(saved_hull["max_health"])
		),
		"upgraded maximum health restored"
	)
	_check(
		ShipManager.has_upgrade(&"reinforced_oak_hull"),
		"installed upgrade restored"
	)
	_check(
		ShipManager.get_active_statuses().has("fire"),
		"ship status effect restored"
	)

	var menu := MAIN_MENU_SCENE.instantiate()
	add_child(menu)
	await get_tree().process_frame
	var continue_button: Button = menu.get_node(
		"MarginContainer/VBoxContainer/ContinueButton"
	)
	_check(not continue_button.disabled, "Continue enables when save exists")
	menu.queue_free()
	await get_tree().process_frame

	_check(
		SaveManager.autosave_before_boss(&"blackfin_saint"),
		"before-boss autosave succeeds"
	)
	var before_snapshot: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(TEST_SAVE_PATH)
	)
	_check(
		before_snapshot["reason"] == "before_boss_blackfin_saint",
		"before-boss reason stored"
	)
	_check(
		before_snapshot["save_metadata"].get("boss_checkpoint", "")
			== "blackfin_saint",
		"boss checkpoint metadata stored"
	)
	_check(
		SaveManager.autosave_after_boss(&"blackfin_saint"),
		"after-boss autosave succeeds"
	)
	var after_snapshot: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(TEST_SAVE_PATH)
	)
	_check(
		after_snapshot["reason"] == "after_boss_blackfin_saint",
		"after-boss reason stored"
	)

	var absolute_test_path := ProjectSettings.globalize_path(TEST_SAVE_PATH)
	var backup_test_path := absolute_test_path + ".bak"
	var temporary_test_path := absolute_test_path + ".tmp"
	_check(
		DirAccess.rename_absolute(absolute_test_path, backup_test_path) == OK,
		"interrupted backup state created"
	)
	_check(
		SaveManager.has_save(),
		"valid interrupted backup recovers automatically"
	)
	_check(
		FileAccess.file_exists(absolute_test_path)
			and not FileAccess.file_exists(backup_test_path),
		"backup promoted to production save"
	)
	_check(
		DirAccess.rename_absolute(absolute_test_path, temporary_test_path) == OK,
		"interrupted temporary state created"
	)
	_check(
		SaveManager.has_save(),
		"valid interrupted temporary save recovers automatically"
	)
	_check(
		FileAccess.file_exists(absolute_test_path)
			and not FileAccess.file_exists(temporary_test_path),
		"temporary save promoted when no backup exists"
	)

	var sentinel_inventory := {"coin": 999}
	GameState.inventory = sentinel_inventory.duplicate()
	_write_text(TEST_SAVE_PATH, "{broken json")
	_check(not SaveManager.load_game(false), "corrupt save rejected")
	_check(
		SaveManager.last_error_id == &"corrupt_save",
		"corrupt save reports precise error"
	)
	_check(
		GameState.inventory == sentinel_inventory,
		"corrupt save does not mutate live state"
	)

	valid_snapshot["save_version"] = 0
	_write_text(TEST_SAVE_PATH, JSON.stringify(valid_snapshot))
	_check(not SaveManager.load_game(false), "old save version rejected")
	_check(
		SaveManager.last_error_id == &"old_save_version",
		"old save reports version error"
	)
	_check(
		GameState.inventory == sentinel_inventory,
		"old save does not mutate live state"
	)

	valid_snapshot["save_version"] = 2
	_write_text(TEST_SAVE_PATH, JSON.stringify(valid_snapshot))
	_check(not SaveManager.load_game(false), "future save version rejected")
	_check(
		SaveManager.last_error_id == &"future_save_version",
		"future save reports version error"
	)
	_check(
		GameState.inventory == sentinel_inventory,
		"future save does not mutate live state"
	)

	valid_snapshot["save_version"] = 1
	valid_snapshot["current_scene"] = GameState.SAILING_SCENE
	_write_text(TEST_SAVE_PATH, JSON.stringify(valid_snapshot))
	_check(not SaveManager.load_game(false), "invalid scene mapping rejected")
	_check(
		SaveManager.last_error_id == &"invalid_scene",
		"invalid scene reports precise error"
	)
	_check(
		GameState.inventory == sentinel_inventory,
		"invalid scene does not mutate live state"
	)

	valid_snapshot["current_scene"] = GameState.PORT_SCENE
	valid_snapshot["ship_state"] = {
		"sections": [],
		"active_statuses": {},
		"installed_upgrades": [],
	}
	_write_text(TEST_SAVE_PATH, JSON.stringify(valid_snapshot))
	_check(not SaveManager.load_game(false), "malformed nested ship rejected")
	_check(
		SaveManager.last_error_id == &"invalid_save",
		"malformed ship reports invalid save"
	)
	_check(
		GameState.inventory == sentinel_inventory,
		"malformed ship does not mutate live state"
	)

	valid_snapshot["ship_state"] = after_snapshot["ship_state"]
	valid_snapshot["crew_roster"] = [{}]
	_write_text(TEST_SAVE_PATH, JSON.stringify(valid_snapshot))
	_check(not SaveManager.load_game(false), "malformed nested crew rejected")
	_check(
		SaveManager.last_error_id == &"invalid_save",
		"malformed crew reports invalid save"
	)
	_check(
		GameState.inventory == sentinel_inventory,
		"malformed crew does not mutate live state"
	)

	SaveManager.delete_save()
	_check(not SaveManager.has_save(), "test save cleaned")
	SaveManager.reset_save_path()
	if _failures.is_empty():
		print("SAVE_PHASE13_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error("SAVE_PHASE13_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _prepare_saved_state() -> void:
	GameState.current_act = 1
	GameState.set_voyage_context(&"port")
	GameState.inventory = {
		"coin": 73,
		"food": 9,
		"medicine": 2,
		"wood": 6,
		"rope": 3,
	}
	GameState.story_flags = {
		"new_bedford_provisioned": true,
		"blackfin_hunt_accepted": true,
		"active_hunt": "blackfin_saint",
	}
	GameState.defeated_bosses = [&"charted_waters_boarder"]
	ShipManager.reset_ship()
	ShipManager.install_health_upgrade(
		&"reinforced_oak_hull",
		&"hull",
		25.0
	)
	ShipManager.damage_section(&"hull", 37.0)
	ShipManager.add_status(&"fire", &"deck")
	CrewManager.reset_crew()
	var port_data := JSON_DATA_LOADER.load_versioned_object(
		PORT_DATA_PATH,
		1,
		["hireable_crew"]
	)
	var hires := JSON_DATA_LOADER.index_records(
		port_data,
		"hireable_crew",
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
		PORT_DATA_PATH
	)
	CrewManager.add_member(hires["cook_mercer"])
	CrewManager.damage_member(&"deckhand_orr", 20.0)
	ObsessionManager.set_obsession(65, false)
	DepthManager.set_depth_tier(3)


func _mutate_live_state() -> void:
	GameState.current_act = 4
	GameState.current_region = &"white_abyss"
	GameState.voyage_state = &"deck"
	GameState.inventory.clear()
	GameState.story_flags.clear()
	GameState.defeated_bosses.clear()
	ShipManager.reset_ship()
	CrewManager.reset_crew()
	ObsessionManager.reset_obsession()
	DepthManager.reset_depth()


func _write_text(path: String, contents: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_failures.append("test save file opened for mutation")
		return
	file.store_string(contents)
	file.close()


func _remove_sidecar(suffix: String) -> void:
	var path := TEST_SAVE_PATH + suffix
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
