extends Node

const CAPTAIN_SCENE := preload(
	"res://scenes/characters/captain/captain.tscn"
)

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var captain: CaptainController = CAPTAIN_SCENE.instantiate()
	add_child(captain)
	await get_tree().process_frame

	var controller := captain.animation_controller
	_check(controller.current_animation == CaptainAnimationController.IDLE, "idle startup")
	_check(controller.attack_collision.disabled, "attack collision disabled at startup")
	_check(
		controller.animated_sprite.offset == Vector2(-64, -150),
		"idle metadata pivot"
	)

	controller.play_attack()
	var observed_active_frames: Dictionary = {}
	for _tick in range(90):
		await get_tree().process_frame
		if controller.current_animation != CaptainAnimationController.ATTACK_HARPOON:
			break
		var frame := controller.animated_sprite.frame
		var expected_active := frame in [2, 3]
		_check(
			controller.attack_hitbox_active == expected_active,
			"attack hitbox state on frame %d" % frame
		)
		_check(
			controller.attack_hitbox.monitoring == expected_active,
			"attack Area2D monitoring on frame %d" % frame
		)
		_check(
			controller.attack_collision.disabled == not expected_active,
			"attack collision shape on frame %d" % frame
		)
		if controller.attack_hitbox_active:
			observed_active_frames[frame] = true

	_check(observed_active_frames.has(2), "attack frame 2 activated")
	_check(observed_active_frames.has(3), "attack frame 3 activated")
	_check(
		controller.current_animation == CaptainAnimationController.IDLE,
		"attack returned to idle"
	)
	_check(controller.attack_collision.disabled, "attack collision disabled after attack")

	controller.play_hurt()
	for _tick in range(30):
		await get_tree().process_frame
		if controller.current_animation == CaptainAnimationController.IDLE:
			break
	_check(
		controller.current_animation == CaptainAnimationController.IDLE,
		"hurt returned to idle"
	)

	captain.die()
	for _tick in range(12):
		await get_tree().process_frame
	_check(
		controller.current_animation == CaptainAnimationController.DEATH,
		"death remains locked"
	)

	captain.revive()
	controller.set_facing(-1.0)
	await get_tree().process_frame
	_check(controller.animated_sprite.scale.x < 0.0, "sprite mirrors left")
	_check(controller.attack_hitbox.position.x < 0.0, "attack hitbox mirrors left")

	if _failures.is_empty():
		print("CAPTAIN_PHASE4_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return

	for failure in _failures:
		push_error("CAPTAIN_PHASE4_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
