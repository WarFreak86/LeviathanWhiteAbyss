extends Node

const SAILING_SCENE := preload("res://scenes/sailing/sailing.tscn")

var _failures: Array[String] = []
var _collision_seen: bool = false


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var sailing_scene: Node2D = SAILING_SCENE.instantiate()
	add_child(sailing_scene)
	await get_tree().process_frame
	await get_tree().physics_frame

	var ship: SailingShip = sailing_scene.get_node("PlayerShip")
	var environment: SailingEnvironment = sailing_scene.get_node(
		"SailingEnvironment"
	)
	var camera: Camera2D = ship.get_node("Camera2D")
	ship.hazard_collided.connect(_on_hazard_collided)

	_check(environment.get_wind_force().length() > 0.0, "wind force configured")
	_check(environment.get_current_force().length() > 0.0, "current force configured")
	_check(camera.enabled, "follow camera enabled")

	ship.set_debug_helm(1.0, 0.0)
	for _tick in range(180):
		await get_tree().physics_frame
	var powered_speed := ship.velocity.length()
	_check(powered_speed > 35.0, "ship accelerates under throttle")
	_check(
		powered_speed <= ship.max_forward_speed + 0.01,
		"ship respects maximum speed"
	)

	var rotation_before_turn := ship.rotation
	ship.set_debug_helm(1.0, 1.0)
	for _tick in range(90):
		await get_tree().physics_frame
	_check(
		absf(angle_difference(rotation_before_turn, ship.rotation)) > 0.12,
		"ship turns under helm input"
	)

	ship.global_position = Vector2(320, -300)
	ship.rotation = PI
	ship.velocity = Vector2(0, 140)
	ship.set_debug_helm(0.0, 0.0)
	for _tick in range(120):
		await get_tree().physics_frame
		if _collision_seen:
			break
	_check(_collision_seen, "placeholder hazard collision detected")

	await get_tree().process_frame
	var speed_label: Label = sailing_scene.get_node(
		"Interface/SailingHUD/NavigationPanel/Margin/VBox/SpeedLabel"
	)
	var wind_label: Label = sailing_scene.get_node(
		"Interface/SailingHUD/NavigationPanel/Margin/VBox/WindLabel"
	)
	var hull_label: Label = sailing_scene.get_node(
		"Interface/SailingHUD/ConditionPanel/Margin/VBox/HullLabel"
	)
	var depth_label: Label = sailing_scene.get_node(
		"Interface/SailingHUD/ConditionPanel/Margin/VBox/DepthLabel"
	)
	_check(not speed_label.text.is_empty(), "speed HUD populated")
	_check(wind_label.text.begins_with("Wind"), "wind HUD populated")
	var hull := ShipManager.get_section(&"hull")
	var expected_hull := "%d / %d" % [
		int(round(float(hull["current_health"]))),
		int(round(float(hull["max_health"]))),
	]
	_check(hull_label.text.contains(expected_hull), "hull HUD populated")
	_check(depth_label.text.contains("charted_waters"), "region HUD context")

	if _failures.is_empty():
		print("SAILING_PHASE5_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return

	for failure in _failures:
		push_error("SAILING_PHASE5_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _on_hazard_collided(_collider: Node) -> void:
	_collision_seen = true


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
