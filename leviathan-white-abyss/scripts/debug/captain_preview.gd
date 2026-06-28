extends Node2D

@onready var captain: CaptainController = %Captain
@onready var animation_controller: CaptainAnimationController = \
	captain.animation_controller
@onready var status_label: Label = %StatusLabel
@onready var hitbox_label: Label = %HitboxLabel


func _process(_delta: float) -> void:
	status_label.text = "State: %s  •  Frame: %d" % [
		animation_controller.current_animation,
		animation_controller.animated_sprite.frame,
	]
	hitbox_label.text = "Harpoon hitbox: %s" % (
		"ACTIVE" if animation_controller.attack_hitbox_active else "inactive"
	)
	hitbox_label.modulate = (
		Color(0.9, 0.28, 0.2)
		if animation_controller.attack_hitbox_active
		else Color(0.55, 0.62, 0.62)
	)


func _on_main_menu_pressed() -> void:
	GameState.return_to_main_menu()
