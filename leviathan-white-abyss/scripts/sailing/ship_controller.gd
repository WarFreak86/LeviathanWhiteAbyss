class_name SailingShip
extends CharacterBody2D

signal speed_changed(speed: float)
signal heading_changed(heading_degrees: float)
signal hazard_collided(collider: Node)

@export_category("Propulsion")
@export_range(1.0, 200.0, 1.0) var forward_acceleration: float = 48.0
@export_range(1.0, 100.0, 1.0) var reverse_acceleration: float = 22.0
@export_range(10.0, 400.0, 1.0) var max_forward_speed: float = 170.0
@export_range(1.0, 200.0, 1.0) var max_reverse_speed: float = 45.0
@export_range(0.0, 100.0, 0.5) var water_drag: float = 16.0

@export_category("Steering")
@export_range(5.0, 180.0, 1.0) var turn_rate_degrees: float = 54.0
@export_range(0.0, 1.0, 0.05) var minimum_steering_authority: float = 0.22
@export_range(0.0, 100.0, 1.0) var full_steering_speed: float = 95.0

@export_category("Environment")
@export_node_path("SailingEnvironment") var environment_path: NodePath
@export_range(0.0, 2.0, 0.05) var wind_influence: float = 0.42
@export_range(0.0, 2.0, 0.05) var current_influence: float = 0.8
@export_range(0.0, 2.0, 0.05) var wave_influence: float = 0.65

@export_category("Collision")
@export_range(0.0, 1.0, 0.05) var collision_velocity_retention: float = 0.28
@export_range(0.0, 2.0, 0.05) var collision_signal_cooldown: float = 0.35

@onready var environment: SailingEnvironment = get_node_or_null(environment_path)

var elapsed_time: float = 0.0
var throttle_input: float = 0.0
var steering_input: float = 0.0
var _collision_cooldown_remaining: float = 0.0
var _debug_helm_override: bool = false
var _debug_throttle: float = 0.0
var _debug_steering: float = 0.0
var propulsion_efficiency: float = 1.0
var steering_efficiency: float = 1.0
var speed_efficiency: float = 1.0


func _physics_process(delta: float) -> void:
	elapsed_time += delta
	_collision_cooldown_remaining = maxf(
		0.0,
		_collision_cooldown_remaining - delta
	)
	_read_helm_input()
	_apply_propulsion(delta)
	_apply_steering(delta)
	_apply_environmental_forces(delta)
	_apply_water_drag(delta)
	_clamp_velocity()
	move_and_slide()
	_handle_collisions()
	speed_changed.emit(velocity.length())
	heading_changed.emit(get_heading_degrees())


func get_heading_degrees() -> float:
	return wrapf(rad_to_deg(rotation), 0.0, 360.0)


func get_speed_knots() -> float:
	return velocity.length() * 0.085


func set_debug_helm(throttle: float, steering: float) -> void:
	_debug_helm_override = true
	_debug_throttle = clampf(throttle, -1.0, 1.0)
	_debug_steering = clampf(steering, -1.0, 1.0)


func clear_debug_helm() -> void:
	_debug_helm_override = false


func set_mast_condition(health_ratio: float, is_disabled: bool) -> void:
	var ratio := clampf(health_ratio, 0.0, 1.0)
	propulsion_efficiency = 0.2 if is_disabled else lerpf(0.45, 1.0, ratio)
	steering_efficiency = 0.3 if is_disabled else lerpf(0.55, 1.0, ratio)
	speed_efficiency = 0.3 if is_disabled else lerpf(0.5, 1.0, ratio)


func _read_helm_input() -> void:
	if _debug_helm_override:
		throttle_input = _debug_throttle
		steering_input = _debug_steering
		return
	throttle_input = Input.get_axis("sailing_brake", "sailing_accelerate")
	steering_input = Input.get_axis("sailing_turn_left", "sailing_turn_right")


func _apply_propulsion(delta: float) -> void:
	if is_zero_approx(throttle_input):
		return
	var forward := Vector2.UP.rotated(rotation)
	var acceleration := (
		forward_acceleration
		if throttle_input > 0.0
		else reverse_acceleration
	)
	velocity += (
		forward
		* throttle_input
		* acceleration
		* propulsion_efficiency
		* delta
	)


func _apply_steering(delta: float) -> void:
	if is_zero_approx(steering_input):
		return
	var speed_ratio := clampf(
		velocity.length() / maxf(full_steering_speed, 1.0),
		0.0,
		1.0
	)
	var authority := lerpf(minimum_steering_authority, 1.0, speed_ratio)
	var travel_direction := signf(
		velocity.dot(Vector2.UP.rotated(rotation))
	)
	if is_zero_approx(travel_direction):
		travel_direction = 1.0
	rotation += (
		steering_input
		* deg_to_rad(turn_rate_degrees)
		* authority
		* steering_efficiency
		* travel_direction
		* delta
	)


func _apply_environmental_forces(delta: float) -> void:
	if environment == null:
		return
	var force := (
		environment.get_wind_force() * wind_influence
		+ environment.get_current_force() * current_influence
		+ environment.get_wave_force(global_position, elapsed_time) * wave_influence
	)
	velocity += force * delta


func _apply_water_drag(delta: float) -> void:
	var drag_this_frame := water_drag * delta
	velocity = velocity.move_toward(Vector2.ZERO, drag_this_frame)


func _clamp_velocity() -> void:
	var forward := Vector2.UP.rotated(rotation)
	var forward_speed := velocity.dot(forward)
	var lateral_velocity := velocity - forward * forward_speed
	var effective_max_forward := max_forward_speed * speed_efficiency
	forward_speed = clampf(
		forward_speed,
		-max_reverse_speed,
		effective_max_forward
	)
	velocity = forward * forward_speed + lateral_velocity
	if velocity.length() > effective_max_forward:
		velocity = velocity.normalized() * effective_max_forward


func _handle_collisions() -> void:
	if get_slide_collision_count() == 0:
		return
	velocity *= collision_velocity_retention
	if _collision_cooldown_remaining > 0.0:
		return
	var collision := get_slide_collision(0)
	var collider := collision.get_collider() as Node
	hazard_collided.emit(collider)
	_collision_cooldown_remaining = collision_signal_cooldown
