extends Node

const SCENE_PATHS := [
	"res://scenes/core/main.tscn",
	"res://scenes/core/main_menu.tscn",
	"res://scenes/ports/port.tscn",
	"res://scenes/sailing/sailing.tscn",
	"res://scenes/deck/deck.tscn",
	"res://scenes/deck/blackfin_parasite.tscn",
	"res://scenes/bosses/blackfin_saint.tscn",
	"res://scenes/bosses/blackfin_hunt_encounter.tscn",
	"res://scenes/characters/captain/captain.tscn",
	"res://scenes/underwater/underwater.tscn",
]

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	ShipManager.reset_ship()
	GameState.clear_voyage_failure()
	for scene_path: String in SCENE_PATHS:
		var resource := load(scene_path) as PackedScene
		_check(resource != null, "%s loads" % scene_path)
		if resource == null:
			continue
		var instance := resource.instantiate()
		_check(instance != null, "%s instantiates" % scene_path)
		if instance != null:
			instance.free()

	if _failures.is_empty():
		print("SCENE_REGRESSION_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error("SCENE_REGRESSION_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
