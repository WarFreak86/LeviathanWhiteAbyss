class_name ShipVisualController
extends Sprite2D

signal damage_stage_changed(previous_stage: StringName, new_stage: StringName)

const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const DATA_SCHEMA_VERSION := 1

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
	var data := JSON_DATA_LOADER.load_versioned_object(
		metadata_path,
		DATA_SCHEMA_VERSION,
		["ship_id", "frame_width", "frame_height", "stages"]
	)
	if data.is_empty():
		return

	var stages := JSON_DATA_LOADER.index_records(
		data,
		"stages",
		["id", "minimum_hull_ratio", "file"],
		metadata_path
	)
	for stage_id_variant: Variant in stages:
		var stage_id := String(stage_id_variant)
		var stage: Dictionary = stages[stage_id]
		var texture_path := String(stage["file"])
		var loaded_texture := load(texture_path) as Texture2D
		if loaded_texture == null:
			push_error("Could not load ship damage texture: %s" % texture_path)
			continue
		stage["minimum_hull_ratio"] = clampf(
			float(stage["minimum_hull_ratio"]),
			0.0,
			1.0
		)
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
