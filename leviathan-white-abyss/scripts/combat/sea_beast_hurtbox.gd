class_name SeaBeastHurtbox
extends Area2D

@export var beast_path: NodePath = NodePath("..")

@onready var beast: TestSeaBeast = get_node(beast_path)


func receive_harpoon_impact(
	damage: float,
	_weak_point_multiplier: float
) -> Dictionary:
	beast.take_damage(damage)
	return {"target": self, "weak_point": false}


func receive_line_damage(damage: float) -> void:
	beast.take_damage(damage)


func is_harpoon_target_valid() -> bool:
	return not beast.is_inactive()
