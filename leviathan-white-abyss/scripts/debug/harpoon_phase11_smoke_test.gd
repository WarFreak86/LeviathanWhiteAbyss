extends Node

const SAILING_SCENE := preload("res://scenes/sailing/sailing.tscn")

var _failures: Array[String] = []
var _attachment_seen: bool = false
var _weak_point_seen: bool = false
var _line_cut_seen: bool = false
var _line_break_seen: bool = false
var _beast_attack_seen: bool = false
var _beast_retreat_seen: bool = false
var _beast_death_seen: bool = false


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	ShipManager.reset_ship()
	ObsessionManager.reset_obsession()
	DepthManager.reset_depth()
	var sailing: Node2D = SAILING_SCENE.instantiate()
	add_child(sailing)
	await get_tree().process_frame
	await get_tree().physics_frame

	var ship: SailingShip = sailing.get_node("PlayerShip")
	var cannon: HarpoonCannon = ship.get_node("HarpoonCannon")
	cannon.harpoon_attached.connect(_on_harpoon_attached)
	cannon.harpoon_line_cut.connect(_on_line_cut)
	cannon.harpoon_line_broken.connect(_on_line_broken)
	_check(
		cannon.weapon_id == &"leviathan_harpoon_cannon",
		"stable harpoon weapon loaded"
	)
	_check(cannon.projectile_scene != null, "harpoon projectile scene assigned")
	_check(
		is_equal_approx(cannon.get_effective_cooldown(), 1.8),
		"base cooldown loaded"
	)
	ObsessionManager.set_obsession(85, false)
	_check(
		cannon.get_effective_cooldown() < cannon.base_cooldown,
		"Obsession reduces harpoon cooldown"
	)
	ObsessionManager.reset_obsession()

	var spawn_event := InputEventAction.new()
	spawn_event.action = &"debug_spawn_sea_beast"
	spawn_event.pressed = true
	sailing._unhandled_input(spawn_event)
	await get_tree().process_frame
	var beasts := get_tree().get_nodes_in_group("sea_beasts")
	_check(beasts.size() == 1, "debug control spawns one test beast")
	var beast := beasts[0] as TestSeaBeast
	beast.set_physics_process(false)
	beast.beast_attacked.connect(_on_beast_attacked)
	beast.beast_retreated.connect(_on_beast_retreated)
	beast.beast_died.connect(_on_beast_died)
	_check(
		beast.beast_id == &"charted_waters_test_beast",
		"stable test beast loaded"
	)
	_check(is_equal_approx(beast.maximum_health, 48.0), "beast health loaded")

	beast.global_position = ship.global_position + Vector2(0.0, -205.0)
	var weak_point: SeaBeastWeakPoint = beast.get_node("WeakPoint")
	cannon.set_debug_aim_direction(
		cannon.muzzle.global_position.direction_to(weak_point.global_position)
	)
	var health_before := beast.current_health
	_check(cannon.try_fire(), "harpoon fires")
	_check(cannon.cooldown_remaining > 0.0, "fire starts cooldown")
	_check(not cannon.try_fire(), "cooldown blocks immediate refire")
	for _frame: int in range(90):
		await get_tree().physics_frame
		if cannon.has_attached_line():
			break
	_check(_attachment_seen, "projectile attaches to beast")
	_check(_weak_point_seen, "weak point detected")
	_check(cannon.has_attached_line(), "harpoon line remains attached")
	_check(cannon.harpoon_line.visible, "harpoon line visual shown")
	_check(beast.current_health < health_before, "impact damage applied")
	_check(
		health_before - beast.current_health >= cannon.impact_damage * 1.9,
		"weak point multiplies impact damage"
	)
	await get_tree().physics_frame
	_check(cannon.line_tension > 0.0, "line tension calculated")

	var health_after_impact := beast.current_health
	for _frame: int in range(30):
		await get_tree().physics_frame
	_check(
		beast.current_health < health_after_impact,
		"tension applies damage over time"
	)
	_check(cannon.cut_line(), "cut-line command succeeds")
	_check(_line_cut_seen, "cut-line signal emitted")
	_check(not cannon.has_attached_line(), "cut line clears attachment")
	_check(not cannon.harpoon_line.visible, "cut line hides visual")

	cannon.cooldown_remaining = 0.0
	beast.state = &"hunting"
	beast.current_health = beast.maximum_health
	beast.global_position = ship.global_position + Vector2(0.0, -190.0)
	cannon.set_debug_aim_direction(
		cannon.muzzle.global_position.direction_to(weak_point.global_position)
	)
	_check(cannon.try_fire(), "harpoon refires after cooldown")
	for _frame: int in range(90):
		await get_tree().physics_frame
		if cannon.has_attached_line():
			break
	beast.global_position = ship.global_position + Vector2(0.0, -500.0)
	await get_tree().physics_frame
	_check(_line_break_seen, "over-tension breaks line")
	_check(not cannon.has_attached_line(), "broken line clears attachment")

	var hull_before := float(ShipManager.get_section(&"hull")["current_health"])
	beast.state = &"hunting"
	beast.perform_attack()
	_check(_beast_attack_seen, "beast attack signal emitted")
	_check(
		float(ShipManager.get_section(&"hull")["current_health"]) < hull_before,
		"beast attack damages hull"
	)

	beast.current_health = beast.maximum_health
	beast.state = &"hunting"
	beast.take_damage(beast.maximum_health * 0.85)
	_check(_beast_retreat_seen, "low-health beast retreats")
	_check(beast.state == &"retreating", "retreat state entered")

	var death_beast: TestSeaBeast = sailing.spawn_test_sea_beast()
	death_beast.set_physics_process(false)
	death_beast.beast_died.connect(_on_beast_died)
	death_beast.take_damage(999.0)
	_check(_beast_death_seen, "lethal damage kills beast")
	_check(death_beast.state == &"dead", "death state entered")

	cannon.cooldown_remaining = 0.0
	ShipManager.damage_section(&"harpoon_platform", 999.0)
	_check(
		not cannon.try_fire(),
		"disabled harpoon platform blocks firing"
	)

	var status_label: Label = sailing.get_node(
		"Interface/SailingHUD/HarpoonPanel/Margin/VBox/HarpoonStatusLabel"
	)
	var beast_label: Label = sailing.get_node(
		"Interface/SailingHUD/HarpoonPanel/Margin/VBox/BeastStatusLabel"
	)
	_check(not status_label.text.is_empty(), "harpoon HUD status populated")
	_check(not beast_label.text.is_empty(), "beast HUD status populated")
	for action: StringName in [
		&"sailing_fire_harpoon",
		&"sailing_cut_harpoon_line",
		&"debug_spawn_sea_beast",
	]:
		_check(InputMap.has_action(action), "%s input exists" % action)
	_check(
		_action_has_physical_key(&"sailing_fire_harpoon", KEY_SPACE),
		"Space maps to harpoon fire"
	)
	_check(
		_action_has_physical_key(&"sailing_cut_harpoon_line", KEY_X),
		"X maps to line cut"
	)
	_check(
		_action_has_physical_key(&"debug_spawn_sea_beast", KEY_F7),
		"F7 maps to beast spawn"
	)

	ShipManager.reset_ship()
	if _failures.is_empty():
		print("HARPOON_PHASE11_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error("HARPOON_PHASE11_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _on_harpoon_attached(_target: Node2D, weak_point: bool) -> void:
	_attachment_seen = true
	_weak_point_seen = weak_point


func _on_line_cut() -> void:
	_line_cut_seen = true


func _on_line_broken() -> void:
	_line_break_seen = true


func _on_beast_attacked() -> void:
	_beast_attack_seen = true


func _on_beast_retreated() -> void:
	_beast_retreat_seen = true


func _on_beast_died() -> void:
	_beast_death_seen = true


func _action_has_physical_key(action: StringName, keycode: Key) -> bool:
	for event: InputEvent in InputMap.action_get_events(action):
		if (
			event is InputEventKey
			and (event as InputEventKey).physical_keycode == keycode
		):
			return true
	return false


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
