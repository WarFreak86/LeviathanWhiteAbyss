class_name CaptainController
extends CharacterBody2D

signal health_changed(current_health: float, maximum_health: float)
signal captain_damaged(amount: float)
signal captain_died
signal attack_landed(target: Node)
signal interaction_performed(target: Node)
signal interaction_target_changed(target: Node)

@export var movement_speed: float = 105.0
@export var maximum_health: float = 100.0
@export var harpoon_damage: float = 1.0
@export var dodge_speed: float = 260.0
@export var dodge_duration: float = 0.18
@export var dodge_cooldown: float = 0.65
@export var debug_preview_enabled: bool = false

@onready var animation_controller: CaptainAnimationController = \
	%AnimationStateController
@onready var attack_hitbox: Area2D = %AttackHitbox
@onready var interaction_area: Area2D = %InteractionArea

var current_health: float
var _dead: bool = false
var _debug_forced_locomotion: bool = false
var _dodge_time_remaining: float = 0.0
var _dodge_cooldown_remaining: float = 0.0
var _dodge_direction := Vector2.RIGHT
var _attack_targets_hit: Dictionary = {}
var _interaction_target: Area2D


func _ready() -> void:
	current_health = maximum_health
	attack_hitbox.area_entered.connect(_on_attack_area_entered)
	animation_controller.captain_animation_started.connect(
		_on_captain_animation_started
	)
	health_changed.emit(current_health, maximum_health)


func _physics_process(delta: float) -> void:
	if _dead:
		velocity = Vector2.ZERO
		return

	_dodge_cooldown_remaining = maxf(_dodge_cooldown_remaining - delta, 0.0)
	if _dodge_time_remaining > 0.0:
		_dodge_time_remaining = maxf(_dodge_time_remaining - delta, 0.0)
		velocity = _dodge_direction * dodge_speed
		move_and_slide()
		_update_interaction_target()
		return

	var movement := Input.get_vector(
		"captain_move_left",
		"captain_move_right",
		"captain_move_up",
		"captain_move_down"
	)
	if (
		Input.is_action_just_pressed("captain_dodge")
	):
		if try_dodge(movement):
			move_and_slide()
			_update_interaction_target()
			return

	if (
		Input.is_action_just_pressed("captain_attack")
		and _dodge_time_remaining <= 0.0
	):
		_debug_forced_locomotion = false
		animation_controller.play_attack()
	if Input.is_action_just_pressed("captain_interact"):
		_try_interact()

	if animation_controller.is_action_locked():
		velocity = Vector2.ZERO
	else:
		velocity = movement * movement_speed
		if not movement.is_zero_approx():
			_debug_forced_locomotion = false
		if not is_zero_approx(movement.x):
			animation_controller.set_facing(movement.x)
		if not _debug_forced_locomotion:
			animation_controller.set_locomotion(not movement.is_zero_approx())
	move_and_slide()
	_update_interaction_target()


func take_damage(amount: float = 1.0) -> void:
	if _dead or amount <= 0.0 or _dodge_time_remaining > 0.0:
		return
	_debug_forced_locomotion = false
	var applied_damage := minf(amount, current_health)
	current_health -= applied_damage
	captain_damaged.emit(applied_damage)
	health_changed.emit(current_health, maximum_health)
	if current_health <= 0.0:
		die()
		return
	animation_controller.play_hurt()


func die() -> void:
	if _dead:
		return
	_dead = true
	_debug_forced_locomotion = false
	velocity = Vector2.ZERO
	_set_interaction_target(null)
	animation_controller.play_death()
	captain_died.emit()


func revive() -> void:
	_dead = false
	_debug_forced_locomotion = false
	current_health = maximum_health
	animation_controller.revive()
	health_changed.emit(current_health, maximum_health)


func is_dead() -> bool:
	return _dead


func is_dodging() -> bool:
	return _dodge_time_remaining > 0.0


func get_modified_harpoon_damage() -> float:
	return harpoon_damage * ObsessionManager.get_combat_damage_modifier()


func try_dodge(input_direction: Vector2) -> bool:
	if (
		_dead
		or _dodge_cooldown_remaining > 0.0
		or animation_controller.is_action_locked()
	):
		return false
	_start_dodge(input_direction)
	return true


func _start_dodge(input_direction: Vector2) -> void:
	_dodge_direction = input_direction.normalized()
	if _dodge_direction.is_zero_approx():
		_dodge_direction = Vector2(
			1.0 if animation_controller.get_facing() > 0.0 else -1.0,
			0.0
		)
	_dodge_time_remaining = dodge_duration
	_dodge_cooldown_remaining = dodge_cooldown
	_debug_forced_locomotion = false
	animation_controller.set_locomotion(true)


func _try_interact() -> bool:
	var candidate := _get_nearest_interaction_target()
	if candidate == null or not candidate.has_method("interact"):
		return false
	var succeeded := bool(candidate.call("interact", self))
	if succeeded:
		interaction_performed.emit(candidate)
	return succeeded


func _get_nearest_interaction_target() -> Area2D:
	var candidates := interaction_area.get_overlapping_areas()
	candidates.sort_custom(
		func(a: Area2D, b: Area2D) -> bool:
			return global_position.distance_squared_to(a.global_position) \
				< global_position.distance_squared_to(b.global_position)
	)
	for candidate: Area2D in candidates:
		if candidate.has_method("interact"):
			return candidate
	return null


func _update_interaction_target() -> void:
	_set_interaction_target(_get_nearest_interaction_target())


func _set_interaction_target(target: Area2D) -> void:
	if _interaction_target == target:
		return
	if (
		is_instance_valid(_interaction_target)
		and _interaction_target.has_method("set_interaction_prompt_visible")
	):
		_interaction_target.call("set_interaction_prompt_visible", false)
	_interaction_target = target
	if (
		is_instance_valid(_interaction_target)
		and _interaction_target.has_method("set_interaction_prompt_visible")
	):
		_interaction_target.call("set_interaction_prompt_visible", true)
	interaction_target_changed.emit(_interaction_target)


func _on_captain_animation_started(animation_id: StringName) -> void:
	if animation_id == CaptainAnimationController.ATTACK_HARPOON:
		_attack_targets_hit.clear()


func _on_attack_area_entered(area: Area2D) -> void:
	if not animation_controller.attack_hitbox_active:
		return
	var target := area.get_parent()
	if target == null or target == self or _attack_targets_hit.has(target):
		return
	if target.has_method("take_damage"):
		_attack_targets_hit[target] = true
		target.call(
			"take_damage",
			get_modified_harpoon_damage()
		)
		attack_landed.emit(target)


func _unhandled_input(event: InputEvent) -> void:
	if not debug_preview_enabled or not OS.is_debug_build():
		return
	if event is InputEventKey and (event as InputEventKey).echo:
		return

	if event.is_action_pressed("debug_captain_idle"):
		_dead = false
		_debug_forced_locomotion = true
		animation_controller.play_animation(CaptainAnimationController.IDLE, true)
	elif event.is_action_pressed("debug_captain_walk"):
		_dead = false
		_debug_forced_locomotion = true
		animation_controller.play_animation(CaptainAnimationController.WALK, true)
	elif event.is_action_pressed("debug_captain_attack"):
		_dead = false
		_debug_forced_locomotion = false
		animation_controller.play_animation(
			CaptainAnimationController.ATTACK_HARPOON,
			true
		)
	elif event.is_action_pressed("debug_captain_hurt"):
		take_damage()
	elif event.is_action_pressed("debug_captain_death"):
		die()
	elif event.is_action_pressed("debug_captain_revive"):
		revive()
