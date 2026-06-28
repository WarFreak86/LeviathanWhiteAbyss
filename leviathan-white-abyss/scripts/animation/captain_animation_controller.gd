class_name CaptainAnimationController
extends Node

signal captain_animation_started(animation_id: StringName)
signal captain_animation_finished(animation_id: StringName)
signal captain_attack_hitbox_enabled(attack_id: StringName)
signal captain_attack_hitbox_disabled(attack_id: StringName)

const IDLE := &"idle"
const WALK := &"walk"
const ATTACK_HARPOON := &"attack_harpoon"
const HURT := &"hurt"
const DEATH := &"death"
const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const DATA_SCHEMA_VERSION := 1

@export_file("*.json") var metadata_path := \
	"res://data/animation/captain_animation_data.json"

@onready var animated_sprite: AnimatedSprite2D = %CaptainSprite
@onready var attack_hitbox: Area2D = %AttackHitbox
@onready var attack_collision: CollisionShape2D = %AttackCollision

var current_animation: StringName = IDLE
var attack_hitbox_active: bool = false
var _animation_data: Dictionary = {}
var _facing: float = 1.0


func _ready() -> void:
	animated_sprite.sprite_frames = animated_sprite.sprite_frames.duplicate(true)
	_load_animation_metadata()
	_apply_metadata_to_sprite_frames()
	animated_sprite.frame_changed.connect(_on_frame_changed)
	animated_sprite.animation_finished.connect(_on_animation_finished)
	set_facing(1.0)
	play_animation(IDLE)


func play_animation(animation_id: StringName, restart: bool = false) -> void:
	if not animated_sprite.sprite_frames.has_animation(animation_id):
		push_warning("Captain animation '%s' is not available." % animation_id)
		return
	if current_animation == animation_id and animated_sprite.is_playing() and not restart:
		return

	_disable_attack_hitbox()
	current_animation = animation_id
	_apply_visual_state(animation_id)
	_apply_animation_pivot(animation_id)
	animated_sprite.play(animation_id)
	captain_animation_started.emit(animation_id)


func set_locomotion(is_moving: bool) -> void:
	if is_action_locked():
		return
	play_animation(WALK if is_moving else IDLE)


func play_attack() -> bool:
	if is_action_locked():
		return false
	play_animation(ATTACK_HARPOON, true)
	return true


func play_hurt() -> bool:
	if current_animation == DEATH:
		return false
	play_animation(HURT, true)
	return true


func play_death() -> void:
	play_animation(DEATH, true)


func revive() -> void:
	play_animation(IDLE, true)


func is_action_locked() -> bool:
	return current_animation in [ATTACK_HARPOON, HURT, DEATH]


func set_facing(direction: float) -> void:
	if is_zero_approx(direction):
		return
	_facing = signf(direction)
	animated_sprite.scale.x = _facing
	attack_hitbox.position.x = absf(attack_hitbox.position.x) * _facing


func get_facing() -> float:
	return _facing


func _load_animation_metadata() -> void:
	var metadata := JSON_DATA_LOADER.load_versioned_object(
		metadata_path,
		DATA_SCHEMA_VERSION,
		["character_id", "visual_variant", "animations"]
	)
	if metadata.is_empty():
		return
	var animations: Variant = metadata.get("animations", {})
	if typeof(animations) != TYPE_DICTIONARY:
		push_error("Captain animation metadata is missing its animations object.")
		return
	for animation_id_variant: Variant in animations:
		var animation_id := String(animation_id_variant)
		var data_variant: Variant = animations[animation_id_variant]
		if typeof(data_variant) != TYPE_DICTIONARY:
			push_error("Captain animation '%s' metadata must be an object." % animation_id)
			continue
		var data: Dictionary = data_variant
		if not JSON_DATA_LOADER.validate_required_fields(
			data,
			["file", "frame_width", "frame_height", "frames", "fps", "loop", "pivot"],
			"%s.animations.%s" % [metadata_path, animation_id]
		):
			continue
		if (
			int(data["frame_width"]) <= 0
			or int(data["frame_height"]) <= 0
			or int(data["frames"]) <= 0
			or float(data["fps"]) <= 0.0
		):
			push_error("Captain animation '%s' has invalid numeric metadata." % animation_id)
			continue
		if typeof(data["pivot"]) != TYPE_DICTIONARY:
			push_error("Captain animation '%s' pivot must be an object." % animation_id)
			continue
		_animation_data[animation_id] = data.duplicate(true)


func _apply_metadata_to_sprite_frames() -> void:
	for animation_id_variant: Variant in _animation_data:
		var animation_id := StringName(animation_id_variant)
		var data_variant: Variant = _animation_data[animation_id_variant]
		if typeof(data_variant) != TYPE_DICTIONARY:
			continue
		if not animated_sprite.sprite_frames.has_animation(animation_id):
			push_warning("Metadata references missing animation '%s'." % animation_id)
			continue

		var data: Dictionary = data_variant
		animated_sprite.sprite_frames.set_animation_speed(
			animation_id,
			float(data.get("fps", 1.0))
		)
		animated_sprite.sprite_frames.set_animation_loop(
			animation_id,
			bool(data.get("loop", false))
		)
		var expected_frames := int(data.get("frames", 0))
		var actual_frames := animated_sprite.sprite_frames.get_frame_count(animation_id)
		if expected_frames != actual_frames:
			push_error(
				"Captain animation '%s' expected %d frames but has %d." % [
					animation_id,
					expected_frames,
					actual_frames,
				]
			)


func _apply_animation_pivot(animation_id: StringName) -> void:
	var data: Dictionary = _animation_data.get(String(animation_id), {})
	var pivot: Dictionary = data.get("pivot", {"x": 64, "y": 150})
	animated_sprite.offset = -Vector2(
		float(pivot.get("x", 64)),
		float(pivot.get("y", 150))
	)


func _apply_visual_state(animation_id: StringName) -> void:
	match animation_id:
		HURT:
			animated_sprite.modulate = Color(1.0, 0.55, 0.5)
		DEATH:
			animated_sprite.modulate = Color(0.4, 0.45, 0.48)
		_:
			animated_sprite.modulate = Color.WHITE


func _on_frame_changed() -> void:
	if current_animation != ATTACK_HARPOON:
		_disable_attack_hitbox()
		return

	var attack_data: Dictionary = _animation_data.get(
		String(ATTACK_HARPOON),
		{}
	)
	var active_frames: Array = attack_data.get("active_hit_frames", [])
	var should_be_active := false
	for active_frame: Variant in active_frames:
		if animated_sprite.frame == int(active_frame):
			should_be_active = true
			break
	if should_be_active:
		_enable_attack_hitbox()
	else:
		_disable_attack_hitbox()


func _on_animation_finished() -> void:
	var finished_animation := current_animation
	_disable_attack_hitbox()
	captain_animation_finished.emit(finished_animation)

	if finished_animation in [ATTACK_HARPOON, HURT]:
		play_animation(IDLE, true)


func _enable_attack_hitbox() -> void:
	if attack_hitbox_active:
		return
	attack_hitbox_active = true
	attack_hitbox.monitoring = true
	attack_collision.set_deferred("disabled", false)
	captain_attack_hitbox_enabled.emit(ATTACK_HARPOON)


func _disable_attack_hitbox() -> void:
	if not attack_hitbox_active and attack_collision.disabled:
		return
	attack_hitbox_active = false
	attack_hitbox.monitoring = false
	attack_collision.set_deferred("disabled", true)
	captain_attack_hitbox_disabled.emit(ATTACK_HARPOON)
