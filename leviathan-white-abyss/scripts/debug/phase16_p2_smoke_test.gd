extends Node

const SAILING_SCENE := preload("res://scenes/sailing/sailing.tscn")

var _failures: Array[String] = []
var _avoided_attacks: Array[StringName] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var original_debug_mode := GameState.debug_mode
	GameState.debug_mode = false
	_prepare_surface_fight()
	var sailing := SAILING_SCENE.instantiate()
	add_child(sailing)
	await get_tree().process_frame
	var encounter: BlackfinHuntEncounter = sailing.get_node(
		"BlackfinHuntEncounter"
	)
	var boss := encounter.get_boss()
	var ship: SailingShip = sailing.get_node("PlayerShip")
	_check(boss != null, "Blackfin boss available for P2 checks")
	if boss != null:
		boss.set_physics_process(false)
		boss.boss_attack_avoided.connect(_on_attack_avoided)
		_check(
			boss.preferred_distance <= 125.0,
			"boss preferred distance stays inside the combat camera"
		)
		await _check_snapshot_attack_avoidance(
			boss,
			ship,
			&"dive_ram",
			&"hull"
		)
		await _check_snapshot_attack_avoidance(
			boss,
			ship,
			&"toxic_spray",
			&"lower_hold"
		)
		await _check_proximity_attack_avoidance(boss, ship)
	_check_hunt_hud_layout(sailing, encounter)

	sailing.queue_free()
	await get_tree().process_frame
	GameState.debug_mode = original_debug_mode
	if _failures.is_empty():
		print("PHASE16_P2_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure: String in _failures:
		push_error("PHASE16_P2_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _check_snapshot_attack_avoidance(
	boss: BlackfinSaint,
	ship: SailingShip,
	attack_id: StringName,
	section_id: StringName
) -> void:
	var before := float(
		ShipManager.get_section(section_id)["current_health"]
	)
	boss.call("_begin_telegraph", attack_id)
	_check(boss.attack_marker.visible, "%s shows an impact marker" % attack_id)
	ship.global_position += Vector2(120.0, 0.0)
	boss.call("_resolve_pending_attack")
	_check(
		is_equal_approx(
			float(ShipManager.get_section(section_id)["current_health"]),
			before
		),
		"%s can be avoided by leaving its marked area" % attack_id
	)
	_check(attack_id in _avoided_attacks, "%s emits avoided feedback" % attack_id)
	await get_tree().process_frame


func _check_proximity_attack_avoidance(
	boss: BlackfinSaint,
	ship: SailingShip
) -> void:
	boss.global_position = ship.global_position + Vector2(120.0, 0.0)
	var before := float(ShipManager.get_section(&"deck")["current_health"])
	boss.call("_begin_telegraph", &"tail_slam")
	ship.global_position = boss.global_position + Vector2(210.0, 0.0)
	boss.call("_resolve_pending_attack")
	_check(
		is_equal_approx(
			float(ShipManager.get_section(&"deck")["current_health"]),
			before
		),
		"tail slam can be avoided by clearing its radius"
	)
	_check(&"tail_slam" in _avoided_attacks, "tail slam emits avoided feedback")
	await get_tree().process_frame


func _check_hunt_hud_layout(
	sailing: Node,
	encounter: BlackfinHuntEncounter
) -> void:
	var hunt_panel := encounter.get_node("Interface/HuntPanel") as Control
	var harpoon_panel := sailing.get_node(
		"Interface/SailingHUD/HarpoonPanel"
	) as Control
	var condition_panel := sailing.get_node(
		"Interface/SailingHUD/ConditionPanel"
	) as Control
	var ship_panel := sailing.get_node(
		"Interface/SailingHUD/ShipSystems/ShipStatusPanel"
	) as Control
	var debug_panel := sailing.get_node(
		"Interface/SailingHUD/ShipSystems/DebugPanel"
	) as Control
	_check(
		not hunt_panel.get_global_rect().intersects(
			harpoon_panel.get_global_rect()
		),
		"hunt HUD does not overlap harpoon HUD"
	)
	_check(
		not hunt_panel.get_global_rect().intersects(
			condition_panel.get_global_rect()
		),
		"hunt HUD does not overlap condition HUD"
	)
	_check(
		not hunt_panel.get_global_rect().intersects(
			ship_panel.get_global_rect()
		),
		"hunt HUD does not overlap ship status HUD"
	)
	_check(not debug_panel.visible, "release debug panel remains fully hidden")


func _on_attack_avoided(attack_id: StringName) -> void:
	_avoided_attacks.append(attack_id)


func _prepare_surface_fight() -> void:
	GameState.clear_voyage_failure()
	GameState.current_region = &"charted_waters"
	GameState.voyage_state = &"sailing"
	GameState.inventory = {"coin": 30, "food": 5, "medicine": 2}
	GameState.story_flags = {
		"blackfin_hunt_accepted": true,
		"active_hunt": "blackfin_saint",
		"blackfin_phase": "surface_fight",
	}
	GameState.defeated_bosses.clear()
	ShipManager.reset_ship()
	CrewManager.reset_crew()
	ObsessionManager.reset_obsession()
	DepthManager.reset_depth()


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
