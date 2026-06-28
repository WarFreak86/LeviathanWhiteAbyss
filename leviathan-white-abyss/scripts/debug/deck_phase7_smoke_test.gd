extends Node

const DECK_SCENE := preload("res://scenes/deck/deck.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	ShipManager.reset_ship()
	var deck := DECK_SCENE.instantiate()
	add_child(deck)
	await get_tree().physics_frame

	var captain: CaptainController = deck.get_node("Captain")
	var enemy: DeckEnemy = deck.get_node("DeckEnemy")
	var repair: DeckRepairStation = deck.get_node("DeckRepairStation")
	var crew := deck.get_node("Crew")
	enemy.set_physics_process(false)

	_check(GameState.voyage_state == &"deck", "deck voyage context")
	_check(crew.get_child_count() == 2, "two placeholder crew")
	for action: StringName in [
		&"debug_captain_idle",
		&"debug_captain_walk",
		&"debug_captain_attack",
		&"debug_captain_hurt",
		&"debug_captain_death",
		&"debug_captain_revive",
		&"debug_damage_deck",
	]:
		_check(InputMap.has_action(action), "debug action %s exists" % action)
	_check(
		_action_has_physical_key(&"debug_damage_deck", KEY_F6),
		"F6 maps to debug deck damage"
	)
	_check(
		_action_has_physical_key(&"debug_captain_idle", KEY_1),
		"1 maps to captain idle preview"
	)
	_check(
		captain.animation_controller.current_animation
			== CaptainAnimationController.IDLE,
		"captain starts idle"
	)
	_check(
		captain.animation_controller.animated_sprite.texture_filter
			== CanvasItem.TEXTURE_FILTER_NEAREST,
		"captain sprite uses nearest filtering"
	)

	var debug_damage_before := float(
		ShipManager.get_section(&"deck")["current_health"]
	)
	var debug_damage_event := InputEventAction.new()
	debug_damage_event.action = &"debug_damage_deck"
	debug_damage_event.pressed = true
	deck._unhandled_input(debug_damage_event)
	_check(
		float(ShipManager.get_section(&"deck")["current_health"])
			== debug_damage_before - 25.0,
		"debug damage action reaches Deck"
	)
	ShipManager.repair_section(&"deck", 999.0)

	var start_x := captain.position.x
	Input.action_press("captain_move_left")
	for _frame in range(8):
		await get_tree().physics_frame
	Input.action_release("captain_move_left")
	_check(captain.position.x < start_x, "captain moves on deck")
	_check(
		captain.animation_controller.current_animation
			== CaptainAnimationController.WALK,
		"walk animation responds to movement"
	)

	_check(captain.try_dodge(Vector2.LEFT), "dodge input accepted")
	_check(captain.is_dodging(), "basic dodge activates")
	for _frame in range(20):
		await get_tree().physics_frame

	captain.position = Vector2(70.0, 240.0)
	Input.action_press("captain_move_left")
	for _frame in range(30):
		await get_tree().physics_frame
	Input.action_release("captain_move_left")
	_check(captain.position.x >= 64.0, "deck bounds contain captain")

	enemy.global_position = captain.global_position + Vector2(34.0, -12.0)
	var enemy_health_before := enemy.current_health
	captain.animation_controller.set_facing(1.0)
	captain.animation_controller.play_attack()
	for _frame in range(70):
		await get_tree().physics_frame
	_check(enemy.current_health < enemy_health_before, "harpoon damages boarder")
	_check(
		captain.animation_controller.current_animation
			== CaptainAnimationController.IDLE,
		"harpoon returns to idle"
	)

	ShipManager.damage_section(&"deck", 40.0)
	var damaged_deck := ShipManager.get_section(&"deck")
	var damaged_health := float(damaged_deck["current_health"])
	captain.global_position = Vector2(390.0, 246.0)
	await get_tree().physics_frame
	_check(not repair.status_label.visible, "repair prompt hidden out of range")
	_check(not captain._try_interact(), "repair fails outside interaction range")
	_check(
		is_equal_approx(
			float(ShipManager.get_section(&"deck")["current_health"]),
			damaged_health
		),
		"out-of-range repair does not change health"
	)
	captain.global_position = repair.global_position + Vector2(-20.0, 0.0)
	for _frame in range(2):
		await get_tree().physics_frame
	_check(repair.status_label.visible, "repair prompt visible in range")
	_check(captain._try_interact(), "in-range repair interaction succeeds")
	var repaired_deck := ShipManager.get_section(&"deck")
	_check(
		float(repaired_deck["current_health"]) > damaged_health,
		"repair restores deck health"
	)

	var captain_health_before := captain.current_health
	var deck_health_before := float(repaired_deck["current_health"])
	enemy.perform_attack()
	_check(captain.current_health < captain_health_before, "enemy damages captain")
	_check(
		float(ShipManager.get_section(&"deck")["current_health"])
			< deck_health_before,
		"enemy damages ship deck"
	)

	ShipManager.reset_ship()
	if _failures.is_empty():
		print("DECK_PHASE7_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error("DECK_PHASE7_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)


func _action_has_physical_key(action: StringName, keycode: Key) -> bool:
	for event: InputEvent in InputMap.action_get_events(action):
		if (
			event is InputEventKey
			and (event as InputEventKey).physical_keycode == keycode
		):
			return true
	return false
