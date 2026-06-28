extends Control

const SECTION_IDS := [
	&"hull",
	&"mast",
	&"deck",
	&"harpoon_platform",
	&"cannons",
	&"lower_hold",
]

@onready var status_label: Label = %ShipStatusLabel
@onready var section_selector: OptionButton = %SectionSelector
@onready var debug_controls: VBoxContainer = %ShipDebugControls
@onready var debug_panel: PanelContainer = get_node("DebugPanel")

var _rows: Dictionary = {}


func _ready() -> void:
	_rows = {
		"hull": [%HullSectionLabel, %HullSectionBar],
		"mast": [%MastSectionLabel, %MastSectionBar],
		"deck": [%DeckSectionLabel, %DeckSectionBar],
		"harpoon_platform": [%HarpoonSectionLabel, %HarpoonSectionBar],
		"cannons": [%CannonsSectionLabel, %CannonsSectionBar],
		"lower_hold": [%HoldSectionLabel, %HoldSectionBar],
	}
	for section_id: StringName in SECTION_IDS:
		var section := ShipManager.get_section(section_id)
		section_selector.add_item(
			String(section.get("display_name", section_id))
		)
		section_selector.set_item_metadata(
			section_selector.item_count - 1,
			String(section_id)
		)

	debug_panel.visible = GameState.debug_mode
	ShipManager.ship_snapshot_changed.connect(_on_snapshot_changed)
	_refresh()


func _on_snapshot_changed(_snapshot: Dictionary) -> void:
	_refresh()


func _refresh() -> void:
	for section_id: StringName in SECTION_IDS:
		var section := ShipManager.get_section(section_id)
		if section.is_empty():
			continue
		var row: Array = _rows[String(section_id)]
		var label := row[0] as Label
		var bar := row[1] as ProgressBar
		var current := float(section["current_health"])
		var maximum := float(section["max_health"])
		var state := String(section["damage_state"])
		var state_suffix := "" if state == "intact" else " [%s]" % state
		label.text = "%s  %d/%d%s" % [
			section.get("display_name", section_id),
			int(round(current)),
			int(round(maximum)),
			state_suffix,
		]
		label.modulate = _state_color(state)
		bar.max_value = maximum
		bar.value = current

	var descriptions := PackedStringArray()
	var active := ShipManager.get_active_statuses()
	for status_id_variant: Variant in active:
		var status_id := String(status_id_variant)
		var status: Dictionary = active[status_id]
		descriptions.append(
			"%s@%s" % [status_id, status.get("section_id", "hull")]
		)
	var hooks := ShipManager.get_active_behavior_hooks()
	for section_id_variant: Variant in hooks:
		var section_id := String(section_id_variant)
		descriptions.append("%s:%s" % [section_id, hooks[section_id]])

	if descriptions.is_empty():
		status_label.text = "Status: clear"
		status_label.modulate = Color(0.55, 0.65, 0.62)
		return

	status_label.text = "Status: " + ", ".join(descriptions)
	status_label.modulate = Color(0.92, 0.38, 0.24)


func _selected_section() -> StringName:
	if section_selector.selected < 0:
		return &"hull"
	return StringName(section_selector.get_item_metadata(section_selector.selected))


func _on_damage_pressed() -> void:
	ShipManager.damage_section(_selected_section(), 25.0)


func _on_repair_pressed() -> void:
	ShipManager.repair_section(_selected_section(), 25.0)


func _on_fire_pressed() -> void:
	if ShipManager.get_active_statuses().has("fire"):
		ShipManager.remove_status(&"fire")
	else:
		ShipManager.add_status(&"fire", _selected_section())


func _on_flood_pressed() -> void:
	if ShipManager.get_active_statuses().has("flooding"):
		ShipManager.remove_status(&"flooding")
	else:
		ShipManager.add_status(&"flooding", _selected_section())


func _on_clear_status_pressed() -> void:
	ShipManager.clear_statuses()


func _state_color(state: String) -> Color:
	match state:
		"damaged":
			return Color(0.86, 0.68, 0.33)
		"critical":
			return Color(0.95, 0.30, 0.18)
		"disabled", "destroyed":
			return Color(0.55, 0.12, 0.10)
		_:
			return Color(0.72, 0.76, 0.68)
