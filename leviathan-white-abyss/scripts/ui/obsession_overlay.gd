extends CanvasLayer

@onready var hallucination: Control = %Hallucination
@onready var veil: ColorRect = %Veil
@onready var whale_silhouette: Polygon2D = %WhaleSilhouette
@onready var whisper_label: Label = %WhisperLabel

var _hallucination_tween: Tween


func _ready() -> void:
	ObsessionManager.hallucination_requested.connect(_on_hallucination_requested)
	hallucination.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not GameState.debug_mode:
		return
	if event is InputEventKey and (event as InputEventKey).echo:
		return
	if event.is_action_pressed("debug_obsession_increase"):
		ObsessionManager.adjust_obsession(10)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("debug_obsession_decrease"):
		ObsessionManager.adjust_obsession(-10)
		get_viewport().set_input_as_handled()


func _on_hallucination_requested(
	event_id: StringName,
	duration: float
) -> void:
	if event_id != &"false_whale_silhouette":
		return
	if _hallucination_tween != null:
		_hallucination_tween.kill()
	hallucination.show()
	veil.modulate.a = 0.0
	whale_silhouette.modulate.a = 0.0
	whisper_label.modulate.a = 0.0
	_hallucination_tween = create_tween()
	_hallucination_tween.set_parallel(true)
	_hallucination_tween.tween_property(veil, "modulate:a", 1.0, 0.12)
	_hallucination_tween.tween_property(
		whale_silhouette,
		"modulate:a",
		0.82,
		0.18
	)
	_hallucination_tween.tween_property(
		whisper_label,
		"modulate:a",
		0.75,
		0.18
	)
	_hallucination_tween.chain().tween_interval(maxf(duration - 0.3, 0.1))
	_hallucination_tween.chain().set_parallel(true)
	_hallucination_tween.tween_property(veil, "modulate:a", 0.0, 0.18)
	_hallucination_tween.tween_property(
		whale_silhouette,
		"modulate:a",
		0.0,
		0.18
	)
	_hallucination_tween.tween_property(
		whisper_label,
		"modulate:a",
		0.0,
		0.18
	)
	_hallucination_tween.chain().tween_callback(hallucination.hide)
