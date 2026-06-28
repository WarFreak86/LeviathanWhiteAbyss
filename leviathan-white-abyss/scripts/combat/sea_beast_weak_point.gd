class_name SeaBeastWeakPoint
extends Area2D

@export var damage_multiplier: float = 2.0
@export var beast_path: NodePath = NodePath("..")

@onready var beast: TestSeaBeast = get_node(beast_path)


func receive_harpoon_impact(
	damage: float,
	weapon_weak_point_multiplier: float
) -> Dictionary:
	damage_multiplier = maxf(weapon_weak_point_multiplier, 1.0)
	beast.take_damage(damage * damage_multiplier)
	return {"target": self, "weak_point": true}


func receive_line_damage(damage: float) -> void:
	beast.take_damage(damage * damage_multiplier)


func is_harpoon_target_valid() -> bool:
	return not beast.is_inactive()
