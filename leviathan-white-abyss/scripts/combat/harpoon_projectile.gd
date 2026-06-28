class_name HarpoonProjectile
extends Area2D

signal harpoon_attached(target: Node2D, weak_point: bool)
signal harpoon_missed

@export var speed: float = 460.0
@export var maximum_lifetime: float = 1.5

var direction := Vector2.UP
var impact_damage: float = 12.0
var weak_point_multiplier: float = 2.0
var _lifetime: float = 0.0
var _resolved: bool = false


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func launch(
	launch_direction: Vector2,
	projectile_speed: float,
	damage: float,
	weak_multiplier: float
) -> void:
	direction = launch_direction.normalized()
	if direction.is_zero_approx():
		direction = Vector2.UP
	speed = projectile_speed
	impact_damage = damage
	weak_point_multiplier = weak_multiplier
	global_rotation = direction.angle() + PI * 0.5


func _physics_process(delta: float) -> void:
	if _resolved:
		return
	global_position += direction * speed * delta
	_lifetime += delta
	if _lifetime >= maximum_lifetime:
		_resolved = true
		harpoon_missed.emit()
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if _resolved or not area.has_method("receive_harpoon_impact"):
		return
	var result_variant: Variant = area.call(
		"receive_harpoon_impact",
		impact_damage,
		weak_point_multiplier
	)
	if typeof(result_variant) != TYPE_DICTIONARY:
		return
	var result: Dictionary = result_variant
	var target := result.get("target") as Node2D
	if target == null:
		return
	_resolved = true
	harpoon_attached.emit(target, bool(result.get("weak_point", false)))
	queue_free()
