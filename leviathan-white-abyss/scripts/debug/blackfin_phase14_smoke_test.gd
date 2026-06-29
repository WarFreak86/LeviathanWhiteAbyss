extends Node

const TEST_SAVE_PATH := "user://leviathan_phase14_test_save.json"
const SAILING_SCENE := preload("res://scenes/sailing/sailing.tscn")
const DECK_SCENE := preload("res://scenes/deck/deck.tscn")
const PORT_SCENE := preload("res://scenes/ports/port.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	SaveManager.set_save_path_for_testing(TEST_SAVE_PATH)
	SaveManager.delete_save()
	_prepare_hunt()

	var sailing := SAILING_SCENE.instantiate()
	add_child(sailing)
	await get_tree().process_frame
	await get_tree().process_frame
	var encounter: BlackfinHuntEncounter = sailing.get_node(
		"BlackfinHuntEncounter"
	)
	var sound_cues: Array[StringName] = []
	encounter.sound_cue_requested.connect(
		func(cue_id: StringName) -> void: sound_cues.append(cue_id)
	)
	encounter.allow_scene_transitions = false
	_check(encounter.phase == &"tracking", "hunt begins in tracking phase")
	_check(encounter.tracking_progress == 0, "tracking starts at zero clues")
	_check(
		String(encounter.get_node(
			"Interface/HuntPanel/VBox/HuntDetailLabel"
		).text).contains("NEXT SIGN"),
		"tracking HUD points toward the next clue"
	)
	_check(
		sailing.get_node(
			"Interface/SailingHUD/ControlsPanel/HBox/PortButton"
		).disabled,
		"return to port is gated during hunt"
	)

	encounter.complete_tracking_for_testing()
	await get_tree().process_frame
	_check(encounter.tracking_progress == 3, "three tracking clues discovered")
	_check(encounter.phase == &"surface_fight", "surface fight begins")
	_check(SaveManager.has_save(), "pre-boss autosave created")
	var boss := encounter.get_boss()
	_check(boss != null, "Blackfin Saint spawned")
	_check(
		is_equal_approx(boss.current_health, boss.maximum_health),
		"boss begins at full health"
	)

	var hull_before := float(
		ShipManager.get_section(&"hull")["current_health"]
	)
	var telegraphed_attacks: Array[StringName] = []
	boss.boss_attack_telegraphed.connect(
		func(attack_id: StringName, _message: String) -> void:
			telegraphed_attacks.append(attack_id)
	)
	boss.force_attack_for_testing(&"dive_ram")
	_check(
		float(ShipManager.get_section(&"hull")["current_health"]) < hull_before,
		"dive-and-ram damages the hull"
	)
	var deck_before := float(
		ShipManager.get_section(&"deck")["current_health"]
	)
	boss.force_attack_for_testing(&"tail_slam")
	_check(
		float(ShipManager.get_section(&"deck")["current_health"]) < deck_before,
		"tail slam damages the deck"
	)
	var hold_before := float(
		ShipManager.get_section(&"lower_hold")["current_health"]
	)
	boss.force_attack_for_testing(&"toxic_spray")
	_check(
		float(ShipManager.get_section(&"lower_hold")["current_health"])
			< hold_before,
		"toxic spray damages the lower hold"
	)
	_check(
		ShipManager.get_active_statuses().has("flooding"),
		"toxic spray applies flooding"
	)
	_check(
		telegraphed_attacks == [
			&"dive_ram",
			&"tail_slam",
			&"toxic_spray",
		],
		"all surface attacks emit clear telegraphs"
	)
	_check(
		&"blackfin_dive_ram_impact" in sound_cues,
		"boss impact emits a sound hook"
	)
	_check(
		encounter.get_node("Interface/ImpactFlash").visible,
		"boss impact produces readable screen feedback"
	)
	var health_before := boss.current_health
	boss.receive_harpoon_damage(24.0, true)
	_check(boss.current_health < health_before, "weak point receives harpoon damage")
	var breach_target := boss.maximum_health * 0.44
	boss.receive_harpoon_damage(boss.current_health - breach_target, true)
	_check(encounter.phase == &"deck_breach", "health threshold starts deck breach")
	_check(
		bool(GameState.story_flags.get("blackfin_deck_breach_active", false)),
		"deck breach persists in voyage state"
	)

	sailing.queue_free()
	await get_tree().process_frame
	var deck := DECK_SCENE.instantiate()
	deck.set("allow_scene_transitions", false)
	add_child(deck)
	await get_tree().process_frame
	_check(
		int(deck.call("get_remaining_parasites")) == 3,
		"three parasites board the deck"
	)
	var panicked_count := 0
	for member: Dictionary in CrewManager.get_roster():
		if String(member.get("status", "")) == "panicked":
			panicked_count += 1
	_check(panicked_count == 2, "two vulnerable crew members panic")
	var captain: CaptainController = deck.get_node("Captain")
	_check(
		captain.animation_controller.play_attack(),
		"captain attack animation remains functional"
	)
	deck.call("defeat_parasites_for_testing")
	await get_tree().process_frame
	_check(
		int(deck.call("get_remaining_parasites")) == 0,
		"parasite wave can be cleared"
	)
	var return_button: Button = deck.get_node(
		"Interface/DeckHUD/ControlsPanel/HBox/ReturnButton"
	)
	_check(not return_button.disabled, "final harpoon return unlocks")
	deck.call("_on_return_to_sailing_pressed")
	_check(
		String(GameState.story_flags.get("blackfin_phase", ""))
			== "final_harpoon",
		"deck victory advances to final harpoon"
	)

	deck.queue_free()
	await get_tree().process_frame
	var obsession_before := GameState.obsession_value
	var depth_before := GameState.depth_tier
	var coin_before := int(GameState.inventory.get("coin", 0))
	sailing = SAILING_SCENE.instantiate()
	add_child(sailing)
	await get_tree().process_frame
	encounter = sailing.get_node("BlackfinHuntEncounter")
	_check(encounter.phase == &"final_harpoon", "surface resumes at final harpoon")
	boss = encounter.get_boss()
	_check(boss != null, "wounded Blackfin Saint restored")
	boss.receive_harpoon_damage(1.0, true)
	await get_tree().process_frame
	_check(encounter.phase == &"defeated", "final weak-point harpoon wins hunt")
	_check(
		&"blackfin_saint" in GameState.defeated_bosses,
		"boss defeat ID recorded"
	)
	_check(
		GameState.obsession_value == obsession_before + 18,
		"victory grants Obsession"
	)
	_check(GameState.depth_tier == depth_before + 1, "victory advances Depth")
	_check(
		int(GameState.inventory.get("coin", 0)) == coin_before + 100,
		"victory grants hunt rewards"
	)
	_check(
		bool(GameState.story_flags.get("blackfin_trophy_upgrade_unlocked", false)),
		"victory unlock flag recorded"
	)
	_check(
		not sailing.get_node(
			"Interface/SailingHUD/ControlsPanel/HBox/PortButton"
		).disabled,
		"return-to-port path unlocks"
	)
	var saved_snapshot: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(TEST_SAVE_PATH)
	)
	_check(
		String(saved_snapshot.get("reason", ""))
			== "after_boss_blackfin_saint",
		"post-boss autosave created"
	)
	var rewarded_coin := int(GameState.inventory.get("coin", 0))
	encounter.call("_on_boss_defeated", &"blackfin_saint")
	_check(
		int(GameState.inventory.get("coin", 0)) == rewarded_coin,
		"victory rewards cannot duplicate"
	)

	sailing.queue_free()
	await get_tree().process_frame
	GameState.set_voyage_context(&"port")
	var port := PORT_SCENE.instantiate() as PortHub
	add_child(port)
	await get_tree().process_frame
	_check(not port.can_leave_port(), "completed contract cannot be repeated")
	_check(
		bool(GameState.story_flags.get("first_mate_blackfin_warning_seen", false)),
		"First Mate return warning delivered"
	)
	var warning_snapshot: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(TEST_SAVE_PATH)
	)
	_check(
		bool(
			warning_snapshot["story_flags"].get(
				"first_mate_blackfin_warning_seen",
				false
			)
		),
		"First Mate warning acknowledgment persists immediately"
	)
	_check(port.execute_action(&"treat_crew"), "port treats panicked crew")
	for member: Dictionary in CrewManager.get_roster():
		_check(
			String(member.get("status", "")) != "panicked",
			"panic status clears through treatment"
		)
	port.queue_free()
	await get_tree().process_frame

	SaveManager.delete_save()
	SaveManager.reset_save_path()
	if _failures.is_empty():
		print("BLACKFIN_PHASE14_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure: String in _failures:
		push_error("BLACKFIN_PHASE14_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _prepare_hunt() -> void:
	GameState.clear_voyage_failure()
	GameState.current_act = 1
	GameState.current_region = &"charted_waters"
	GameState.voyage_state = &"sailing"
	GameState.inventory = {"coin": 30, "food": 5, "medicine": 2}
	GameState.story_flags = {
		"blackfin_hunt_accepted": true,
		"active_hunt": "blackfin_saint",
	}
	GameState.defeated_bosses.clear()
	GameState.save_metadata.clear()
	ShipManager.reset_ship()
	CrewManager.reset_crew()
	ObsessionManager.reset_obsession()
	DepthManager.reset_depth()


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
