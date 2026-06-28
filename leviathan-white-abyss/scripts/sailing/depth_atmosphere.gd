extends Node2D

@onready var world_tint: CanvasModulate = %WorldTint
@onready var fog_veil: ColorRect = %FogVeil
@onready var upper_fog: ColorRect = %UpperFog
@onready var lower_fog: ColorRect = %LowerFog
@onready var depth_banner: Label = %DepthBanner

var _banner_tween: Tween


func _ready() -> void:
	DepthManager.depth_modifiers_changed.connect(_on_depth_modifiers_changed)
	DepthManager.depth_tier_changed.connect(_on_depth_tier_changed)
	depth_banner.hide()
	_apply_atmosphere()


func _unhandled_input(event: InputEvent) -> void:
	if not GameState.debug_mode:
		return
	if event is InputEventKey and (event as InputEventKey).echo:
		return
	if event.is_action_pressed("debug_depth_increase"):
		DepthManager.adjust_depth_tier(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("debug_depth_decrease"):
		DepthManager.adjust_depth_tier(-1)
		get_viewport().set_input_as_handled()


func _on_depth_modifiers_changed(_modifiers: Dictionary) -> void:
	_apply_atmosphere()


func _on_depth_tier_changed(_previous_tier: int, _new_tier: int) -> void:
	_show_depth_banner()


func _apply_atmosphere() -> void:
	world_tint.color = DepthManager.get_atmosphere_color()
	var fog_opacity := DepthManager.get_fog_opacity()
	fog_veil.color.a = fog_opacity
	upper_fog.color.a = fog_opacity * 0.85
	lower_fog.color.a = fog_opacity * 0.72


func _show_depth_banner() -> void:
	if _banner_tween != null:
		_banner_tween.kill()
	depth_banner.text = "DEPTH %d — %s" % [
		GameState.depth_tier,
		DepthManager.get_display_name().to_upper(),
	]
	depth_banner.show()
	depth_banner.modulate.a = 0.0
	_banner_tween = create_tween()
	_banner_tween.tween_property(depth_banner, "modulate:a", 1.0, 0.15)
	_banner_tween.tween_interval(0.65)
	_banner_tween.tween_property(depth_banner, "modulate:a", 0.0, 0.25)
	_banner_tween.tween_callback(depth_banner.hide)
