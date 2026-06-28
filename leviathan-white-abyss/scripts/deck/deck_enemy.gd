class_name DeckEnemy
extends CharacterBody2D

signal health_changed(current_health: float, maximum_health: float)
signal enemy_died
signal attack_performed

const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const DATA_SCHEMA_VERSION := 1

@export var enemy_id: StringName = &"charted_waters_boarder"
@export_file("*.json") var data_path := "res://data/enemies/deck_enemies.json"
@export var maximum_health: float = 3.0
@export var movement_speed: float = 42.0
@export var attack_range: float = 46.0
@export var attack_cooldown: float = 1.15
@export var captain_damage: float = 12.0
@export var deck_damage: float = 7.0
@export var ship_section_id: StringName = &"deck"
@export var target_path: NodePath

@onready var target: CaptainController = get_node_or_null(target_path)
@onready var body_visual: Polygon2D = %BodyVisual

var current_health: float
var _attack_cooldown_remaining: float = 0.0
var _dead: bool = false


func _ready() -> void:
	_load_enemy_definition()
	current_health = maximum_health
	health_changed.emit(current_health, maximum_health)


func _physics_process(delta: float) -> void:
	if _dead or target == null or target.is_dead():
		velocity = Vector2.ZERO
		return
	_attack_cooldown_remaining = maxf(
		_attack_cooldown_remaining - delta,
		0.0
	)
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
	if _dead or amount <= 0.0:
		return
	current_health = maxf(current_health - amount, 0.0)
	health_changed.emit(current_health, maximum_health)
	body_visual.modulate = Color(1.0, 0.5, 0.42)
	var tween := create_tween()
	tween.tween_property(body_visual, "modulate", Color.WHITE, 0.12)
	if current_health <= 0.0:
		_die()


func perform_attack() -> void:
	if _dead or target == null:
		return
	_attack_cooldown_remaining = attack_cooldown
	target.take_damage(captain_damage)
	ShipManager.damage_section(ship_section_id, deck_damage)
	attack_performed.emit()


func is_dead() -> bool:
	return _dead


func _die() -> void:
	_dead = true
	velocity = Vector2.ZERO
	collision_layer = 0
	collision_mask = 0
	%Hurtbox.collision_layer = 0
	body_visual.modulate = Color(0.22, 0.24, 0.24, 0.7)
	enemy_died.emit()


func _load_enemy_definition() -> void:
	var data := JSON_DATA_LOADER.load_versioned_object(
		data_path,
		DATA_SCHEMA_VERSION,
		["enemies"]
	)
	if data.is_empty():
		return
	var definitions := JSON_DATA_LOADER.index_records(
		data,
		"enemies",
		[
			"id",
			"name",
			"enemy_type",
			"max_health",
			"damage",
			"movement_profile",
			"attack_profile",
			"weaknesses",
			"depth_min",
			"depth_max",
			"loot_table",
			"ship_damage",
		],
		data_path
	)
	var key := String(enemy_id)
	if not definitions.has(key):
		push_error("Enemy definition '%s' is missing from %s." % [key, data_path])
		return
	var definition: Dictionary = definitions[key]
	var ship_damage_variant: Variant = definition["ship_damage"]
	if typeof(ship_damage_variant) != TYPE_DICTIONARY:
		push_error("Enemy '%s' ship_damage must be an object." % key)
		return
	var ship_damage: Dictionary = ship_damage_variant
	if not JSON_DATA_LOADER.validate_required_fields(
		ship_damage,
		["section_id", "amount"],
		"%s.enemies.%s.ship_damage" % [data_path, key]
	):
		return

	maximum_health = maxf(float(definition["max_health"]), 1.0)
	captain_damage = maxf(float(definition["damage"]), 0.0)
	movement_speed = maxf(float(definition.get("movement_speed", movement_speed)), 0.0)
	attack_range = maxf(float(definition.get("attack_range", attack_range)), 1.0)
	attack_cooldown = maxf(
		float(definition.get("attack_cooldown", attack_cooldown)),
		0.05
	)
	ship_section_id = StringName(ship_damage["section_id"])
	deck_damage = maxf(float(ship_damage["amount"]), 0.0)
	var depth_danger := DepthManager.get_encounter_danger_modifier()
	maximum_health *= depth_danger
	captain_damage *= depth_danger
	deck_damage *= depth_danger
