class_name HarpoonCannon
extends Node2D

signal harpoon_fired
signal harpoon_attached(target: Node2D, weak_point: bool)
signal harpoon_line_cut
signal harpoon_line_broken
signal cooldown_changed(remaining: float, maximum: float)
signal tension_changed(value: float)

const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const DATA_SCHEMA_VERSION := 1

@export var weapon_id: StringName = &"leviathan_harpoon_cannon"
@export_file("*.json") var data_path := "res://data/combat/ship_harpoon.json"
@export var projectile_scene: PackedScene
@export var projectile_speed: float = 460.0
@export var impact_damage: float = 12.0
@export var weak_point_multiplier: float = 2.0
@export var damage_over_time: float = 3.0
@export var base_cooldown: float = 1.8
@export var maximum_line_length: float = 340.0
@export var line_break_tension: float = 1.15
@export var minimum_damage_tension: float = 0.25

@onready var muzzle: Marker2D = %Muzzle
@onready var harpoon_line: Line2D = %HarpoonLine

var cooldown_remaining: float = 0.0
var line_tension: float = 0.0
var attached_target: Node2D
var attached_to_weak_point: bool = false
var _debug_aim_enabled: bool = false
var _debug_aim_direction := Vector2.UP


func _ready() -> void:
	_load_definition()
	harpoon_line.hide()


func _physics_process(delta: float) -> void:
	cooldown_remaining = maxf(cooldown_remaining - delta, 0.0)
	_update_aim()
	_update_line(delta)
	cooldown_changed.emit(cooldown_remaining, get_effective_cooldown())


func try_fire() -> bool:
	if (
		cooldown_remaining > 0.0
		or projectile_scene == null
		or not ShipManager.is_section_operational(&"harpoon_platform")
		or is_instance_valid(attached_target)
	):
		return false
	var projectile := projectile_scene.instantiate() as HarpoonProjectile
	if projectile == null:
		return false
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = muzzle.global_position
	projectile.harpoon_attached.connect(_on_projectile_attached)
	projectile.launch(
		get_aim_direction(),
		projectile_speed,
		impact_damage,
		weak_point_multiplier
	)
	cooldown_remaining = get_effective_cooldown()
	harpoon_fired.emit()
	return true


func cut_line() -> bool:
	if not is_instance_valid(attached_target):
		return false
	_clear_line()
	harpoon_line_cut.emit()
	return true


func get_aim_direction() -> Vector2:
	if _debug_aim_enabled:
		return _debug_aim_direction
	return Vector2.UP.rotated(global_rotation)


func get_effective_cooldown() -> float:
	return base_cooldown * ObsessionManager.get_harpoon_cooldown_modifier()


func set_debug_aim_direction(direction: Vector2) -> void:
	_debug_aim_enabled = true
	_debug_aim_direction = direction.normalized()
	if _debug_aim_direction.is_zero_approx():
		_debug_aim_direction = Vector2.UP


func clear_debug_aim() -> void:
	_debug_aim_enabled = false


func has_attached_line() -> bool:
	return is_instance_valid(attached_target)


func _update_aim() -> void:
	var direction := (
		_debug_aim_direction
		if _debug_aim_enabled
		else global_position.direction_to(get_global_mouse_position())
	)
	if direction.is_zero_approx():
		return
	global_rotation = direction.angle() + PI * 0.5


func _update_line(delta: float) -> void:
	if not is_instance_valid(attached_target):
		if attached_target != null:
			_clear_line()
		return
	if (
		attached_target.has_method("is_harpoon_target_valid")
		and not bool(attached_target.call("is_harpoon_target_valid"))
	):
		_clear_line()
		return
	var distance := muzzle.global_position.distance_to(
		attached_target.global_position
	)
	line_tension = distance / maxf(maximum_line_length, 1.0)
	harpoon_line.points = PackedVector2Array([
		to_local(muzzle.global_position),
		to_local(attached_target.global_position),
	])
	harpoon_line.show()
	tension_changed.emit(line_tension)
	if line_tension >= line_break_tension:
		_clear_line()
		harpoon_line_broken.emit()
		return
	if line_tension >= minimum_damage_tension:
		attached_target.call(
			"receive_line_damage",
			damage_over_time * line_tension * delta
		)


func _on_projectile_attached(target: Node2D, weak_point: bool) -> void:
	attached_target = target
	attached_to_weak_point = weak_point
	harpoon_line.show()
	harpoon_attached.emit(target, weak_point)


func _clear_line() -> void:
	attached_target = null
	attached_to_weak_point = false
	line_tension = 0.0
	harpoon_line.clear_points()
	harpoon_line.hide()
	tension_changed.emit(0.0)


func _load_definition() -> void:
	var data := JSON_DATA_LOADER.load_versioned_object(
		data_path,
		DATA_SCHEMA_VERSION,
		["weapons"]
	)
	if data.is_empty():
		return
	var definitions := JSON_DATA_LOADER.index_records(
		data,
		"weapons",
		[
			"id",
			"projectile_speed",
			"impact_damage",
			"weak_point_multiplier",
			"damage_over_time",
			"cooldown",
			"maximum_line_length",
			"line_break_tension",
			"minimum_damage_tension",
		],
		data_path
	)
	var key := String(weapon_id)
	if not definitions.has(key):
		push_error("Harpoon weapon '%s' is missing from %s." % [key, data_path])
		return
	var definition: Dictionary = definitions[key]
	projectile_speed = maxf(float(definition["projectile_speed"]), 1.0)
	impact_damage = maxf(float(definition["impact_damage"]), 0.0)
	weak_point_multiplier = maxf(float(definition["weak_point_multiplier"]), 1.0)
	damage_over_time = maxf(float(definition["damage_over_time"]), 0.0)
	base_cooldown = maxf(float(definition["cooldown"]), 0.05)
	maximum_line_length = maxf(float(definition["maximum_line_length"]), 1.0)
	line_break_tension = maxf(float(definition["line_break_tension"]), 1.0)
	minimum_damage_tension = clampf(
		float(definition["minimum_damage_tension"]),
		0.0,
		line_break_tension
	)
