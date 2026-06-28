extends Node

const SAILING_SCENE := preload("res://scenes/sailing/sailing.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var sailing_scene: Node2D = SAILING_SCENE.instantiate()
	add_child(sailing_scene)
	await get_tree().process_frame
	ShipManager.reset_ship()
	await get_tree().process_frame

	var ship: SailingShip = sailing_scene.get_node("PlayerShip")
	var visual: ShipVisualController = ship.get_node("ShipVisual")
	var collision := ship.get_node("CollisionShape2D") as CollisionShape2D

	_check(not ship.has_node("Hull"), "placeholder hull polygon removed")
	_check(not ship.has_node("Deck"), "placeholder deck polygon removed")
	_check(not ship.has_node("Mast"), "placeholder mast polygon removed")
	_check(not ship.has_node("Sail"), "placeholder sail polygon removed")
	_check(visual.current_stage == &"base", "base stage at full hull")
	_check(visual.texture != null, "base texture loaded")
	if visual.texture != null:
		_check(visual.texture.get_size() == Vector2(160, 96), "runtime texture size")
	_check(is_equal_approx(visual.rotation, PI * 0.5), "side-view art rotated forward")
	_check(visual.scale == Vector2(0.68, 0.68), "gameplay display scale")
	var capsule := collision.shape as CapsuleShape2D
	_check(capsule != null and capsule.height >= 95.0, "collision matches new ship length")

	ShipManager.damage_section(&"hull", 31.0)
	_check(visual.current_stage == &"light_damage", "light damage stage threshold")
	ShipManager.damage_section(&"hull", 51.0)
	_check(visual.current_stage == &"heavy_damage", "heavy damage stage threshold")
	ShipManager.damage_section(&"hull", 78.0)
	_check(visual.current_stage == &"critical_damage", "critical damage stage threshold")
	ShipManager.repair_section(&"hull", 999.0)
	_check(visual.current_stage == &"base", "repair restores base stage")

	if _failures.is_empty():
		print("SHIP_VISUAL_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return

	for failure in _failures:
		push_error("SHIP_VISUAL_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
