class_name DeckRepairStation
extends Area2D

signal repair_completed(section_id: StringName, amount: float)

@export var section_id: StringName = &"deck"
@export var repair_amount: float = 22.0

@onready var status_label: Label = %StatusLabel


func _ready() -> void:
	ShipManager.ship_snapshot_changed.connect(_on_ship_snapshot_changed)
	status_label.visible = false
	_refresh_status()


func interact(_actor: Node) -> bool:
	var before := ShipManager.get_section(section_id)
	if before.is_empty():
		return false
	var previous_health := float(before["current_health"])
	if not ShipManager.repair_section(section_id, repair_amount):
		return false
	var after := ShipManager.get_section(section_id)
	var repaired := float(after["current_health"]) - previous_health
	repair_completed.emit(section_id, repaired)
	return true


func _on_ship_snapshot_changed(_snapshot: Dictionary) -> void:
	_refresh_status()


func set_interaction_prompt_visible(is_visible: bool) -> void:
	status_label.visible = is_visible


func _refresh_status() -> void:
	if not is_node_ready():
		return
	var section := ShipManager.get_section(section_id)
	if section.is_empty():
		status_label.text = "REPAIR STATION"
		return
	status_label.text = "DECK PLANKS  %d/%d\n[E] REPAIR" % [
		roundi(float(section["current_health"])),
		roundi(float(section["max_health"])),
	]
