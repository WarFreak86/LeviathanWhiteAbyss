class_name ShipVisualController
extends Sprite2D

signal damage_stage_changed(previous_stage: StringName, new_stage: StringName)

@export_file("*.json") var metadata_path := "res://data/ship/ship_visuals.json"

var current_stage: StringName = &"base"
var _stages: Array[Dictionary] = []
var _textures: Dictionary = {}


func _ready() -> void:
	_load_metadata()
	ShipManager.ship_snapshot_changed.connect(_on_ship_snapshot_changed)
	refresh_from_hull()


func refresh_from_hull() -> void:
	if _stages.is_empty():
		return
	var hull := ShipManager.get_section(&"hull")
	if hull.is_empty():
		_apply_stage(&"base")
		return
	var health_ratio := (
		float(hull["current_health"])
		/ maxf(float(hull["max_health"]), 1.0)
	)
	for stage: Dictionary in _stages:
		if health_ratio >= float(stage["minimum_hull_ratio"]):
			_apply_stage(StringName(stage["id"]))
			return
	_apply_stage(StringName(_stages.back()["id"]))


func _load_metadata() -> void:
	if not FileAccess.file_exists(metadata_path):
		push_error("Ship visual metadata is missing: %s" % metadata_path)
		return
	var file := FileAccess.open(metadata_path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Ship visual metadata must contain a JSON object.")
		return

	var data: Dictionary = parsed
	var stages_variant: Variant = data.get("stages", [])
	if typeof(stages_variant) != TYPE_ARRAY:
		push_error("Ship visual metadata is missing its stages array.")
		return

	for stage_variant: Variant in stages_variant:
		if typeof(stage_variant) != TYPE_DICTIONARY:
			continue
		var stage: Dictionary = stage_variant
		var stage_id := String(stage.get("id", ""))
		var texture_path := String(stage.get("file", ""))
		if stage_id.is_empty() or texture_path.is_empty():
			continue
		var loaded_texture := load(texture_path) as Texture2D
		if loaded_texture == null:
			push_error("Could not load ship damage texture: %s" % texture_path)
			continue
		_stages.append(stage.duplicate(true))
		_textures[stage_id] = loaded_texture

	_stages.sort_custom(
		func(first: Dictionary, second: Dictionary) -> bool:
			return (
				float(first["minimum_hull_ratio"])
				> float(second["minimum_hull_ratio"])
			)
	)
	rotation = deg_to_rad(float(data.get("sailing_rotation_degrees", 90.0)))


func _apply_stage(stage_id: StringName) -> void:
	var key := String(stage_id)
	if not _textures.has(key):
		return
	var previous_stage := current_stage
	current_stage = stage_id
	texture = _textures[key]
	if previous_stage != current_stage:
		damage_stage_changed.emit(previous_stage, current_stage)


func _on_ship_snapshot_changed(_snapshot: Dictionary) -> void:
	refresh_from_hull()
