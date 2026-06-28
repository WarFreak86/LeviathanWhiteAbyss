class_name TestSeaBeast
extends CharacterBody2D

signal health_changed(current: float, maximum: float)
signal beast_attacked
signal beast_retreated
signal beast_died

const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const DATA_SCHEMA_VERSION := 1

@export var beast_id: StringName = &"charted_waters_test_beast"
@export_file("*.json") var data_path := "res://data/enemies/sea_beasts.json"
@export var target_path: NodePath
@export var maximum_health: float = 48.0
@export var movement_speed: float = 34.0
@export var attack_range: float = 105.0
@export var attack_cooldown: float = 1.8
@export var hull_damage: float = 8.0
@export_range(0.0, 1.0, 0.01) var retreat_health_ratio: float = 0.16

@onready var target: Node2D = get_node_or_null(target_path)
@onready var body_visual: Polygon2D = %BodyVisual

var current_health: float
var state: StringName = &"hunting"
var _attack_cooldown_remaining: float = 0.0


func _ready() -> void:
	_load_definition()
	current_health = maximum_health
	add_to_group("sea_beasts")
	health_changed.emit(current_health, maximum_health)


func _physics_process(delta: float) -> void:
	if state == &"dead":
		velocity = Vector2.ZERO
		return
	if target == null:
		velocity = Vector2.ZERO
		return
	_attack_cooldown_remaining = maxf(
		_attack_cooldown_remaining - delta,
		0.0
	)
	if state == &"retreating":
		velocity = target.global_position.direction_to(global_position) \
			* movement_speed * 1.4
		move_and_slide()
		return
	var distance := global_position.distance_to(target.global_position)
	if distance > attack_range:
		velocity = global_position.direction_to(target.global_position) \
			* movement_speed
		move_and_slide()
		return
	velocity = Vector2.ZERO
	if _attack_cooldown_remaining <= 0.0:
		perform_attack()


func take_damage(amount: float) -> void:
	if is_inactive() or amount <= 0.0:
		return
	current_health = maxf(current_health - amount, 0.0)
	health_changed.emit(current_health, maximum_health)
	if current_health <= 0.0:
		_die()
	elif current_health / maximum_health <= retreat_health_ratio:
		retreat()


func perform_attack() -> void:
	if state != &"hunting":
		return
	_attack_cooldown_remaining = attack_cooldown
	ShipManager.damage_section(&"hull", hull_damage)
	beast_attacked.emit()


func retreat() -> void:
	if state != &"hunting":
		return
	state = &"retreating"
	body_visual.modulate = Color(0.58, 0.62, 0.62)
	beast_retreated.emit()


func is_inactive() -> bool:
	return state in [&"retreating", &"dead"]


func _die() -> void:
	state = &"dead"
	velocity = Vector2.ZERO
	collision_layer = 0
	collision_mask = 0
	%Hurtbox.collision_layer = 0
	%WeakPoint.collision_layer = 0
	body_visual.modulate = Color(0.22, 0.25, 0.25, 0.7)
	beast_died.emit()


func _load_definition() -> void:
	var data := JSON_DATA_LOADER.load_versioned_object(
		data_path,
		DATA_SCHEMA_VERSION,
		["sea_beasts"]
	)
	if data.is_empty():
		return
	var definitions := JSON_DATA_LOADER.index_records(
		data,
		"sea_beasts",
		[
			"id",
			"name",
			"max_health",
			"movement_speed",
			"attack_range",
			"attack_cooldown",
			"hull_damage",
			"retreat_health_ratio",
			"depth_min",
			"depth_max",
		],
		data_path
	)
	var key := String(beast_id)
	if not definitions.has(key):
		push_error("Sea beast '%s' is missing from %s." % [key, data_path])
		return
	var definition: Dictionary = definitions[key]
	var danger := DepthManager.get_encounter_danger_modifier()
	maximum_health = maxf(float(definition["max_health"]) * danger, 1.0)
	movement_speed = maxf(float(definition["movement_speed"]) * danger, 0.0)
	attack_range = maxf(float(definition["attack_range"]), 1.0)
	attack_cooldown = maxf(float(definition["attack_cooldown"]) / danger, 0.1)
	hull_damage = maxf(float(definition["hull_damage"]) * danger, 0.0)
	retreat_health_ratio = clampf(
		float(definition["retreat_health_ratio"]),
		0.0,
		1.0
	)
