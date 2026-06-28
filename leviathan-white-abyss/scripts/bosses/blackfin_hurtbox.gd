extends Area2D

@export var boss_path: NodePath = NodePath("..")
@export var weak_point: bool = false

@onready var boss: BlackfinSaint = get_node(boss_path)


func receive_harpoon_impact(
	damage: float,
	weak_point_multiplier: float
) -> Dictionary:
	var applied_damage := damage
	if weak_point:
		applied_damage *= maxf(weak_point_multiplier, 1.0)
	boss.receive_harpoon_damage(applied_damage, weak_point)
	return {"target": self, "weak_point": weak_point}


func receive_line_damage(damage: float) -> void:
	boss.receive_line_damage(damage, weak_point)


func is_harpoon_target_valid() -> bool:
	return boss.is_harpoon_target_valid()
