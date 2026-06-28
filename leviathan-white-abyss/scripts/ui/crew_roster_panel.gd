extends CanvasLayer

@onready var panel: PanelContainer = %Panel
@onready var summary_label: Label = %SummaryLabel
@onready var roster_label: Label = %RosterLabel
@onready var morale_button: Button = %MoraleButton
@onready var injure_button: Button = %InjureButton
@onready var reset_button: Button = %ResetButton


func _ready() -> void:
	CrewManager.crew_roster_changed.connect(_on_roster_changed)
	CrewManager.crew_member_changed.connect(_on_member_changed)
	CrewManager.crew_morale_changed.connect(_on_morale_changed)
	morale_button.visible = GameState.debug_mode
	injure_button.visible = GameState.debug_mode
	reset_button.visible = GameState.debug_mode
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("crew_roster"):
		panel.visible = not panel.visible
		get_viewport().set_input_as_handled()


func _refresh() -> void:
	summary_label.text = "MORALE  %d  %s    MUTINY RISK  %d%%" % [
		roundi(CrewManager.overall_morale),
		String(CrewManager.morale_state).to_upper(),
		roundi(CrewManager.mutiny_risk * 100.0),
	]
	var lines: Array[String] = []
	for member: Dictionary in CrewManager.get_roster():
		lines.append("%-18s  %-10s  HP %3d  M %3d  L %3d  %s / %s" % [
			String(member["name"]),
			String(member["role"]).replace("_", " "),
			roundi(float(member["health"])),
			roundi(float(member["morale"])),
			roundi(float(member["loyalty"])),
			String(member["injury_state"]).to_upper(),
			String(member["status"]).to_upper(),
		])
	roster_label.text = "\n".join(lines)


func _on_roster_changed(_roster: Array[Dictionary]) -> void:
	_refresh()


func _on_member_changed(_crew_id: StringName, _member: Dictionary) -> void:
	_refresh()


func _on_morale_changed(_value: float, _state: StringName) -> void:
	_refresh()


func _on_close_pressed() -> void:
	panel.hide()


func show_roster() -> void:
	_refresh()
	panel.show()


func _on_morale_pressed() -> void:
	CrewManager.adjust_all_morale(-10.0)


func _on_injure_pressed() -> void:
	for member: Dictionary in CrewManager.get_roster():
		if String(member["status"]) not in ["dead", "missing"]:
			CrewManager.damage_member(StringName(member["id"]), 25.0)
			return


func _on_reset_pressed() -> void:
	CrewManager.reset_crew()
