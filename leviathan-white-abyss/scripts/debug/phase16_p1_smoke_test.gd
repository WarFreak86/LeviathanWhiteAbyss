extends Node

const TEST_SAVE_PATH := "user://leviathan_phase16_p1_test_save.json"
const SAILING_SCENE := preload("res://scenes/sailing/sailing.tscn")
const DECK_SCENE := preload("res://scenes/deck/deck.tscn")

var _failures: Array[String] = []
var _physical_weak_attach_seen: bool = false


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	SaveManager.set_save_path_for_testing(TEST_SAVE_PATH)
	SaveManager.delete_save()
	await _test_physical_final_harpoon()
	await _test_sailing_failure_cancels_deck_transition()
	await _test_deck_failure_cancels_sailing_transition()
	SaveManager.delete_save()
	SaveManager.reset_save_path()

	if _failures.is_empty():
		print("PHASE16_P1_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure: String in _failures:
		push_error("PHASE16_P1_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _test_physical_final_harpoon() -> void:
	_prepare_hunt(&"sailing", &"final_harpoon")
	GameState.story_flags["blackfin_health"] = 50.0
	var sailing := SAILING_SCENE.instantiate()
	add_child(sailing)
	await get_tree().process_frame
	var encounter: BlackfinHuntEncounter = sailing.get_node(
		"BlackfinHuntEncounter"
	)
	var boss := encounter.get_boss()
	var cannon: HarpoonCannon = sailing.get_node(
		"PlayerShip/HarpoonCannon"
	)
	_check(boss != null, "final-harpoon boss restored")
	if boss == null:
		sailing.queue_free()
		await get_tree().process_frame
		return
	boss.set_physics_process(false)
	boss.global_position = cannon.muzzle.global_position + Vector2(-180.0, 0.0)
	_check(
		boss.hurtbox.collision_layer == 0,
		"general body hurtbox disables for final harpoon"
	)
	_check(
		boss.weak_point.collision_layer == 16,
		"final weak point remains a projectile target"
	)
	_physical_weak_attach_seen = false
	cannon.harpoon_attached.connect(_on_physical_harpoon_attached)
	cannon.set_debug_aim_direction(
		cannon.muzzle.global_position.direction_to(
			boss.weak_point.global_position
		)
	)
	_check(cannon.try_fire(), "real final harpoon projectile fires")
	for _frame: int in range(90):
		await get_tree().process_frame
		if encounter.phase == &"defeated":
			break
	_check(
		_physical_weak_attach_seen,
		"projectile reaches the physical weak point"
	)
	_check(
		encounter.phase == &"defeated",
		"physical weak-point impact completes the hunt"
	)
	sailing.queue_free()
	await get_tree().process_frame


func _test_sailing_failure_cancels_deck_transition() -> void:
	_prepare_hunt(&"sailing", &"surface_fight")
	var sailing := SAILING_SCENE.instantiate()
	add_child(sailing)
	await get_tree().process_frame
	var encounter: BlackfinHuntEncounter = sailing.get_node(
		"BlackfinHuntEncounter"
	)
	encounter.call("_on_deck_breach_requested")
	GameState.begin_voyage_failure(&"ship_sunk", "Transition race test.")
	await get_tree().create_timer(0.6).timeout
	_check(
		get_tree().current_scene == self,
		"ship failure cancels delayed Deck scene change"
	)
	_check(
		GameState.voyage_state == &"failure",
		"ship failure remains the active voyage state"
	)
	sailing.queue_free()
	await get_tree().process_frame
	GameState.clear_voyage_failure()


func _test_deck_failure_cancels_sailing_transition() -> void:
	_prepare_hunt(&"deck", &"deck_breach")
	GameState.story_flags["blackfin_deck_breach_active"] = true
	var deck := DECK_SCENE.instantiate()
	add_child(deck)
	await get_tree().process_frame
	deck.call("defeat_parasites_for_testing")
	await get_tree().process_frame
	deck.call("_on_return_to_sailing_pressed")
	var captain: CaptainController = deck.get_node("Captain")
	captain.die()
	await get_tree().create_timer(0.4).timeout
	_check(
		get_tree().current_scene == self,
		"captain death cancels delayed Sailing scene change"
	)
	_check(
		GameState.voyage_state == &"failure",
		"captain death remains the active voyage state"
	)
	_check(
		bool(GameState.story_flags.get("blackfin_deck_breach_active", false)),
		"failed return preserves Deck breach checkpoint state"
	)
	_check(
		String(GameState.story_flags.get("blackfin_phase", ""))
			== "deck_breach",
		"failed return does not advance to final harpoon"
	)
	deck.queue_free()
	await get_tree().process_frame
	GameState.clear_voyage_failure()


func _prepare_hunt(
	voyage_state: StringName,
	blackfin_phase: StringName
) -> void:
	GameState.clear_voyage_failure()
	GameState.current_act = 1
	GameState.current_region = &"charted_waters"
	GameState.voyage_state = voyage_state
	GameState.inventory = {"coin": 30, "food": 5, "medicine": 2}
	GameState.story_flags = {
		"blackfin_hunt_accepted": true,
		"active_hunt": "blackfin_saint",
		"blackfin_phase": String(blackfin_phase),
	}
	GameState.defeated_bosses.clear()
	GameState.save_metadata.clear()
	ShipManager.reset_ship()
	CrewManager.reset_crew()
	ObsessionManager.reset_obsession()
	DepthManager.reset_depth()


func _on_physical_harpoon_attached(
	_target: Node2D,
	weak: bool
) -> void:
	_physical_weak_attach_seen = weak


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
