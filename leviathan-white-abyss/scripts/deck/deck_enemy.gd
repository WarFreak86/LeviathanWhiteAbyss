class_name DeckEnemy
extends CharacterBody2D

signal health_changed(current_health: float, maximum_health: float)
signal enemy_died
signal attack_performed

@export var maximum_health: float = 3.0
@export var movement_speed: float = 42.0
@export var attack_range: float = 46.0
@export var attack_cooldown: float = 1.15
@export var captain_damage: float = 12.0
@export var deck_damage: float = 7.0
@export var target_path: NodePath

@onready var target: CaptainController = get_node_or_null(target_path)
@onready var body_visual: Polygon2D = %BodyVisual

var current_health: float
var _attack_cooldown_remaining: float = 0.0
var _dead: bool = false


func _ready() -> void:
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
	ShipManager.damage_section(&"deck", deck_damage)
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
