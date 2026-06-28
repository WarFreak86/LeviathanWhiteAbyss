extends Node

# Coordinates state that must survive scene changes; domain systems will own gameplay rules.
signal voyage_state_changed(previous_state: StringName, new_state: StringName)
signal new_game_started
signal voyage_failed(failure_id: StringName, message: String)
signal voyage_failure_cleared

const MAIN_MENU_SCENE := "res://scenes/core/main_menu.tscn"
const PORT_SCENE := "res://scenes/ports/port.tscn"
const SAILING_SCENE := "res://scenes/sailing/sailing.tscn"
const DECK_SCENE := "res://scenes/deck/deck.tscn"
const UNDERWATER_SCENE := "res://scenes/underwater/underwater.tscn"

var current_act: int = 1
var current_region: StringName = &"new_bedford"
var voyage_state: StringName = &"main_menu"
var obsession_value: int = 0
var obsession_tier: StringName = &"rational"
var depth_value: int = 0
var depth_tier: int = 0
var ship_state: Dictionary = {}
var crew_roster: Array[Dictionary] = []
var inventory: Dictionary = {}
var story_flags: Dictionary = {}
var defeated_bosses: Array[StringName] = []
var save_metadata: Dictionary = {}
var captain_visual_variant: StringName = &"captain_act_1"
var debug_mode: bool = OS.is_debug_build()
var voyage_failure_active: bool = false
var voyage_failure_id: StringName = &""
var voyage_failure_message: String = ""


func start_new_game() -> void:
	clear_voyage_failure()
	current_act = 1
	current_region = &"new_bedford"
	obsession_value = 0
	obsession_tier = &"rational"
	depth_value = 0
	depth_tier = 0
	ship_state.clear()
	crew_roster.clear()
	inventory.clear()
	story_flags.clear()
	defeated_bosses.clear()
	save_metadata.clear()
	captain_visual_variant = &"captain_act_1"
	new_game_started.emit()
	change_voyage_state(&"port", PORT_SCENE)


func change_voyage_state(new_state: StringName, scene_path: String) -> void:
	if scene_path.is_empty():
		push_error("Cannot change voyage state without a scene path.")
		return

	var previous_state := voyage_state
	set_voyage_context(new_state)

	var error := get_tree().change_scene_to_file(scene_path)
	if error != OK:
		set_voyage_context(previous_state)
		push_error("Failed to load scene '%s' (error %s)." % [scene_path, error])


func set_voyage_context(new_state: StringName) -> void:
	var previous_state := voyage_state
	voyage_state = new_state
	_update_region_for_state(new_state)
	if previous_state != new_state:
		voyage_state_changed.emit(previous_state, new_state)


func return_to_main_menu() -> void:
	clear_voyage_failure()
	change_voyage_state(&"main_menu", MAIN_MENU_SCENE)


func begin_voyage_failure(
	failure_id: StringName,
	message: String
) -> bool:
	if voyage_failure_active:
		return false
	voyage_failure_active = true
	voyage_failure_id = failure_id
	voyage_failure_message = message
	set_voyage_context(&"failure")
	voyage_failed.emit(failure_id, message)
	return true


func clear_voyage_failure() -> void:
	if not voyage_failure_active:
		return
	voyage_failure_active = false
	voyage_failure_id = &""
	voyage_failure_message = ""
	voyage_failure_cleared.emit()


func _update_region_for_state(new_state: StringName) -> void:
	match new_state:
		&"port":
			current_region = &"new_bedford"
		&"sailing", &"deck":
			current_region = &"charted_waters"
