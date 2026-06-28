class_name BlackfinSaint
extends CharacterBody2D

signal boss_health_changed(current: float, maximum: float)
signal boss_phase_changed(boss_id: StringName, phase_id: StringName)
signal boss_attack_telegraphed(attack_id: StringName, message: String)
signal boss_attack_resolved(
	attack_id: StringName,
	section_id: StringName,
	damage: float
)
signal boss_attack_avoided(attack_id: StringName)
signal deck_breach_requested
signal boss_defeated(boss_id: StringName)
signal sound_cue_requested(cue_id: StringName)

const DATA_PATH := "res://data/bosses/blackfin_saint.json"
const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const DATA_SCHEMA_VERSION := 1

@export var movement_speed: float = 48.0
@export var preferred_distance: float = 125.0

@onready var body_visual: Polygon2D = %BodyVisual
@onready var telegraph_label: Label = %TelegraphLabel
@onready var hurtbox: Area2D = %Hurtbox
@onready var weak_point: Area2D = %WeakPoint
@onready var attack_marker: Node2D = %AttackMarker

var boss_id: StringName = &"blackfin_saint"
var target: Node2D
var maximum_health: float = 180.0
var current_health: float = 180.0
var phase: StringName = &"surface_fight"
var definition: Dictionary = {}
var _attack_ids: Array[StringName] = []
var _attack_index: int = 0
var _attack_cooldown: float = 1.5
var _telegraph_remaining: float = 0.0
var _pending_attack: StringName = &""
var _telegraph_target_position := Vector2.ZERO
var _force_attack_connection: bool = false
var _deck_breach_emitted: bool = false
var _dead: bool = false


func _ready() -> void:
	_load_definition()
	current_health = maximum_health
	telegraph_label.hide()
	_refresh_phase_visual()
	boss_health_changed.emit(current_health, maximum_health)


func configure(
	target_node: Node2D,
	start_phase: StringName,
	saved_health: float = -1.0
) -> void:
	target = target_node
	set_phase(start_phase)
	if saved_health >= 0.0:
		current_health = clampf(saved_health, 1.0, maximum_health)
	boss_health_changed.emit(current_health, maximum_health)


func _physics_process(delta: float) -> void:
	if _dead or target == null or phase == &"deck_breach":
		velocity = Vector2.ZERO
		return
	if _pending_attack.is_empty():
		_update_movement()
	else:
		velocity = Vector2.ZERO
	_update_attack(delta)


func receive_harpoon_damage(amount: float, is_weak_point: bool) -> void:
	if _dead or phase not in [&"surface_fight", &"final_harpoon"]:
		return
	if phase == &"final_harpoon":
		if not is_weak_point:
			_show_telegraph("Only the exposed wound will finish it.")
			return
		_take_damage(current_health)
		return
	_take_damage(amount)


func receive_line_damage(amount: float, is_weak_point: bool) -> void:
	if phase == &"final_harpoon":
		return
	receive_harpoon_damage(amount, is_weak_point)


func is_harpoon_target_valid() -> bool:
	return not _dead and phase in [&"surface_fight", &"final_harpoon"]


func set_phase(next_phase: StringName) -> void:
	if phase == next_phase and next_phase != &"surface_fight":
		return
	phase = next_phase
	_pending_attack = &""
	_telegraph_remaining = 0.0
	attack_marker.hide()
	_attack_cooldown = 1.25
	_refresh_phase_visual()
	boss_phase_changed.emit(boss_id, phase)


func force_attack_for_testing(attack_id: StringName) -> void:
	if not _attack_ids.has(attack_id):
		return
	_begin_telegraph(attack_id)
	_telegraph_remaining = 0.0
	_force_attack_connection = true
	_resolve_pending_attack()
	_force_attack_connection = false


func _take_damage(amount: float) -> void:
	if amount <= 0.0:
		return
	current_health = maxf(current_health - amount, 0.0)
	sound_cue_requested.emit(&"blackfin_hurt")
	boss_health_changed.emit(current_health, maximum_health)
	body_visual.modulate = Color(1.0, 0.55, 0.52)
	var tween := create_tween()
	tween.tween_property(body_visual, "modulate", Color.WHITE, 0.16)
	if current_health <= 0.0:
		_die()
		return
	var breach_ratio := float(
		definition.get("deck_breach_health_ratio", 0.45)
	)
	if (
		phase == &"surface_fight"
		and current_health / maximum_health <= breach_ratio
		and not _deck_breach_emitted
	):
		_deck_breach_emitted = true
		set_phase(&"deck_breach")
		deck_breach_requested.emit()


func _update_movement() -> void:
	var distance := global_position.distance_to(target.global_position)
	if phase == &"final_harpoon":
		var final_position := target.global_position + Vector2(0.0, -125.0)
		velocity = global_position.direction_to(final_position) * movement_speed * 0.45
	elif distance > preferred_distance + 15.0:
		velocity = global_position.direction_to(target.global_position) * movement_speed
	elif distance < preferred_distance - 15.0:
		velocity = target.global_position.direction_to(global_position) * movement_speed
	else:
		velocity = global_position.direction_to(target.global_position).orthogonal() \
			* movement_speed * 0.65
	move_and_slide()


func _update_attack(delta: float) -> void:
	if phase == &"final_harpoon":
		_show_telegraph("FINAL HARPOON — strike the open wound.")
		return
	if not _pending_attack.is_empty():
		_telegraph_remaining -= delta
		if _telegraph_remaining <= 0.0:
			_resolve_pending_attack()
		return
	_attack_cooldown = maxf(_attack_cooldown - delta, 0.0)
	if _attack_cooldown <= 0.0 and not _attack_ids.is_empty():
		_begin_telegraph(_attack_ids[_attack_index % _attack_ids.size()])
		_attack_index += 1


func _begin_telegraph(attack_id: StringName) -> void:
	var profiles: Dictionary = definition.get("attack_profiles", {})
	var profile: Dictionary = profiles.get(String(attack_id), {})
	_pending_attack = attack_id
	_telegraph_remaining = float(definition.get("telegraph_duration", 0.8))
	_telegraph_target_position = target.global_position
	attack_marker.global_position = _telegraph_target_position
	attack_marker.show()
	var message := String(profile.get("telegraph", "The Saint attacks!"))
	_show_telegraph(message)
	boss_attack_telegraphed.emit(attack_id, message)
	sound_cue_requested.emit(StringName("blackfin_%s_telegraph" % attack_id))


func _resolve_pending_attack() -> void:
	if _pending_attack.is_empty():
		return
	var attack_id := _pending_attack
	_pending_attack = &""
	telegraph_label.hide()
	attack_marker.hide()
	var profiles: Dictionary = definition.get("attack_profiles", {})
	var profile: Dictionary = profiles.get(String(attack_id), {})
	if not _attack_connects(profile):
		boss_attack_avoided.emit(attack_id)
		sound_cue_requested.emit(
			StringName("blackfin_%s_avoided" % attack_id)
		)
		_attack_cooldown = maxf(float(profile.get("cooldown", 3.0)), 0.2)
		return
	var section_id := StringName(profile.get("ship_section", "hull"))
	var damage := float(profile.get("damage", 0.0))
	ShipManager.damage_section(section_id, damage)
	var status_id := StringName(profile.get("status_effect", ""))
	if not String(status_id).is_empty():
		ShipManager.add_status(status_id, section_id, 1.0)
	boss_attack_resolved.emit(attack_id, section_id, damage)
	sound_cue_requested.emit(StringName("blackfin_%s_impact" % attack_id))
	_attack_cooldown = maxf(float(profile.get("cooldown", 3.0)), 0.2)


func _attack_connects(profile: Dictionary) -> bool:
	if _force_attack_connection:
		return true
	if target == null:
		return false
	var hit_radius := maxf(float(profile.get("hit_radius", 0.0)), 0.0)
	match String(profile.get("avoidance", "unavoidable")):
		"proximity":
			return global_position.distance_to(target.global_position) \
				<= hit_radius
		"target_snapshot":
			return _telegraph_target_position.distance_to(
				target.global_position
			) <= hit_radius
		_:
			return true


func _show_telegraph(message: String) -> void:
	telegraph_label.text = message
	telegraph_label.show()


func _die() -> void:
	_dead = true
	velocity = Vector2.ZERO
	phase = &"defeated"
	hurtbox.collision_layer = 0
	weak_point.collision_layer = 0
	body_visual.modulate = Color(0.22, 0.24, 0.22, 0.72)
	telegraph_label.text = "The false saint rolls beneath the gray water."
	telegraph_label.show()
	sound_cue_requested.emit(&"blackfin_defeated")
	boss_phase_changed.emit(boss_id, phase)
	boss_defeated.emit(boss_id)


func _refresh_phase_visual() -> void:
	if not is_node_ready():
		return
	weak_point.visible = phase in [&"surface_fight", &"final_harpoon"]
	hurtbox.collision_layer = 0 if phase == &"final_harpoon" else 16
	if phase == &"final_harpoon":
		weak_point.modulate = Color(1.0, 0.62, 0.35)
		body_visual.modulate = Color(0.66, 0.64, 0.58)
	else:
		weak_point.modulate = Color.WHITE
		body_visual.modulate = Color.WHITE


func _load_definition() -> void:
	definition = JSON_DATA_LOADER.load_versioned_object(
		DATA_PATH,
		DATA_SCHEMA_VERSION,
		[
			"id",
			"name",
			"act",
			"region",
			"max_health",
			"phases",
			"weak_points",
			"attacks",
			"rewards",
			"depth_increase",
			"obsession_gain",
			"story_flags_on_defeat",
		]
	)
	if definition.is_empty():
		return
	boss_id = StringName(definition["id"])
	maximum_health = maxf(float(definition["max_health"]), 1.0)
	for attack_variant: Variant in definition["attacks"]:
		_attack_ids.append(StringName(attack_variant))
