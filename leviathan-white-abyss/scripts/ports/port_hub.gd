class_name PortHub
extends Control

const DATA_PATH := "res://data/ports/new_bedford.json"
const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const DATA_SCHEMA_VERSION := 1

@onready var captain: CaptainController = %Captain
@onready var location_title: Label = %LocationTitle
@onready var location_description: Label = %LocationDescription
@onready var action_list: VBoxContainer = %ActionList
@onready var result_label: Label = %ResultLabel
@onready var ledger_label: Label = %LedgerLabel
@onready var voyage_label: Label = %VoyageLabel
@onready var leave_button: Button = %LeaveButton
@onready var crew_roster_panel: CanvasLayer = %CrewRosterPanel

var _locations: Dictionary = {}
var _hireable_crew: Dictionary = {}
var _upgrades: Dictionary = {}
var _supply_crate: Dictionary = {}
var _selected_location: StringName = &"tavern"


func _ready() -> void:
	GameState.set_voyage_context(&"port")
	ShipManager.ensure_initialized()
	CrewManager.ensure_initialized()
	captain.set_physics_process(false)
	_load_data()
	_ensure_starting_inventory()
	_connect_location_buttons()
	select_location(&"tavern")
	_refresh_port_state()
	_show_pending_return_event()


func select_location(location_id: StringName) -> void:
	var key := String(location_id)
	if not _locations.has(key):
		return
	_selected_location = location_id
	var location: Dictionary = _locations[key]
	location_title.text = String(location["name"])
	location_description.text = String(location["description"])
	for child: Node in action_list.get_children():
		child.queue_free()
	var actions_variant: Variant = location.get("actions", [])
	if typeof(actions_variant) != TYPE_ARRAY:
		return
	for action_variant: Variant in actions_variant:
		if typeof(action_variant) != TYPE_DICTIONARY:
			continue
		var action: Dictionary = action_variant
		var button := Button.new()
		button.text = String(action.get("label", action.get("id", "Action")))
		button.pressed.connect(
			_on_action_pressed.bind(StringName(action.get("id", "")))
		)
		action_list.add_child(button)


func execute_action(action_id: StringName) -> bool:
	var action := _find_action(action_id)
	if action.is_empty():
		return _report(false, "That service is unavailable.")
	var succeeded := false
	match action_id:
		&"view_crew":
			crew_roster_panel.call("show_roster")
			succeeded = _report(true, "The ship's company ledger is open.")
		&"hire_cook_mercer":
			succeeded = _hire_crew(&"cook_mercer", int(action["cost"]))
		&"repair_ship":
			succeeded = _repair_ship(int(action["cost"]))
		&"buy_reinforced_hull":
			succeeded = _buy_upgrade(
				&"reinforced_oak_hull",
				int(action["cost"])
			)
		&"buy_supplies":
			succeeded = _buy_supplies(int(action["cost"]))
		&"treat_crew":
			succeeded = _treat_crew(int(action["cost"]))
		&"accept_counsel":
			succeeded = _accept_counsel(int(action["cost"]))
		&"accept_blackfin_hunt":
			succeeded = _accept_blackfin_hunt()
		_:
			succeeded = _report(false, "That service is not implemented.")
	_refresh_port_state()
	return succeeded


func can_leave_port() -> bool:
	return (
		String(GameState.story_flags.get("active_hunt", ""))
			== "blackfin_saint"
		and &"blackfin_saint" not in GameState.defeated_bosses
	)


func _on_action_pressed(action_id: StringName) -> void:
	execute_action(action_id)


func _on_location_pressed(location_id: StringName) -> void:
	select_location(location_id)


func _on_leave_port_pressed() -> void:
	if not can_leave_port():
		_report(false, "Accept a hunt before casting off.")
		return
	GameState.change_voyage_state(&"sailing", GameState.SAILING_SCENE)


func _on_main_menu_pressed() -> void:
	GameState.return_to_main_menu()


func _on_save_pressed() -> void:
	if SaveManager.save_game(&"manual_port", true):
		_report(true, "Voyage saved at New Bedford.")
	else:
		_report(false, SaveManager.last_error_message)


func _hire_crew(crew_id: StringName, cost: int) -> bool:
	var key := String(crew_id)
	if not CrewManager.get_member(crew_id).is_empty():
		return _report(false, "That sailor is already aboard.")
	if not _hireable_crew.has(key):
		return _report(false, "No such sailor is available.")
	if not _spend_coin(cost):
		return _report(false, "Not enough coin to hire this sailor.")
	if not CrewManager.add_member(_hireable_crew[key]):
		_refund_coin(cost)
		return _report(false, "The hiring ledger rejected the contract.")
	return _report(true, "Ada Mercer signs on as cook.")


func _repair_ship(cost: int) -> bool:
	var damaged := false
	for section_variant: Variant in ShipManager.get_sections().values():
		var section: Dictionary = section_variant
		if float(section["current_health"]) < float(section["max_health"]):
			damaged = true
			break
	if not damaged and ShipManager.get_active_statuses().is_empty():
		return _report(false, "The Leviathan needs no yard work.")
	if not _spend_coin(cost):
		return _report(false, "Not enough coin for shipyard repairs.")
	for section_id_variant: Variant in ShipManager.get_sections():
		ShipManager.repair_section(StringName(section_id_variant), 9999.0)
	ShipManager.clear_statuses()
	return _report(true, "The yard makes every section seaworthy.")


func _buy_upgrade(upgrade_id: StringName, cost: int) -> bool:
	var key := String(upgrade_id)
	if ShipManager.has_upgrade(upgrade_id):
		return _report(false, "That upgrade is already installed.")
	if not _upgrades.has(key):
		return _report(false, "That upgrade is unavailable.")
	if not _spend_coin(cost):
		return _report(false, "Not enough coin for the hull reinforcement.")
	var upgrade: Dictionary = _upgrades[key]
	if not ShipManager.install_health_upgrade(
		upgrade_id,
		StringName(upgrade["section_id"]),
		float(upgrade["max_health_bonus"])
	):
		_refund_coin(cost)
		return _report(false, "The shipyard could not install the upgrade.")
	return _report(true, "Reinforced oak is bolted into the hull.")


func _buy_supplies(cost: int) -> bool:
	if not _spend_coin(cost):
		return _report(false, "Not enough coin for a supply crate.")
	for resource_id_variant: Variant in _supply_crate:
		var resource_id := String(resource_id_variant)
		GameState.inventory[resource_id] = (
			int(GameState.inventory.get(resource_id, 0))
			+ int(_supply_crate[resource_id])
		)
	CrewManager.refresh_morale()
	return _report(true, "Food, medicine, timber, and rope are loaded.")


func _treat_crew(cost: int) -> bool:
	var needs_treatment := false
	for member: Dictionary in CrewManager.get_roster():
		if (
			String(member["status"]) != "dead"
			and (
				float(member["health"]) < 100.0
				or String(member["injury_state"]) != "healthy"
				or String(member["status"]) == "panicked"
			)
		):
			needs_treatment = true
			break
	if not needs_treatment:
		return _report(false, "No living crew member needs treatment.")
	if not _spend_coin(cost):
		return _report(false, "Not enough coin for treatment.")
	var healed := CrewManager.heal_all_active()
	return _report(true, "%d crew treated." % healed)


func _accept_counsel(cost: int) -> bool:
	if GameState.obsession_value <= 0 and CrewManager.overall_morale >= 100.0:
		return _report(false, "There is no counsel the captain will hear.")
	if not _spend_coin(cost):
		return _report(false, "Not enough coin for chapel dues.")
	ObsessionManager.adjust_obsession(-10)
	CrewManager.adjust_all_morale(5.0)
	return _report(true, "The captain listens. For now.")


func _accept_blackfin_hunt() -> bool:
	if &"blackfin_saint" in GameState.defeated_bosses:
		return _report(false, "The Blackfin Saint is already dead.")
	if bool(GameState.story_flags.get("blackfin_hunt_accepted", false)):
		return _report(false, "The Blackfin contract is already signed.")
	GameState.story_flags["blackfin_hunt_accepted"] = true
	GameState.story_flags["active_hunt"] = "blackfin_saint"
	return _report(true, "BLACKFIN SAINT accepted. The harbor mouth waits.")


func _spend_coin(cost: int) -> bool:
	var coins := int(GameState.inventory.get("coin", 0))
	if cost < 0 or coins < cost:
		return false
	GameState.inventory["coin"] = coins - cost
	return true


func _refund_coin(amount: int) -> void:
	GameState.inventory["coin"] = int(GameState.inventory.get("coin", 0)) + amount


func _report(succeeded: bool, message: String) -> bool:
	result_label.text = message
	result_label.modulate = (
		Color(0.68, 0.78, 0.62)
		if succeeded
		else Color(0.82, 0.48, 0.4)
	)
	return succeeded


func _refresh_port_state() -> void:
	var hull := ShipManager.get_section(&"hull")
	ledger_label.text = (
		"COIN %d   FOOD %d   MED %d   WOOD %d   ROPE %d\n"
		+ "CREW %d   MORALE %d %s   HULL %d/%d"
	) % [
		int(GameState.inventory.get("coin", 0)),
		int(GameState.inventory.get("food", 0)),
		int(GameState.inventory.get("medicine", 0)),
		int(GameState.inventory.get("wood", 0)),
		int(GameState.inventory.get("rope", 0)),
		CrewManager.get_active_crew_count(),
		roundi(CrewManager.overall_morale),
		String(CrewManager.morale_state).to_upper(),
		roundi(float(hull.get("current_health", 0.0))),
		roundi(float(hull.get("max_health", 0.0))),
	]
	var hunt_accepted := can_leave_port()
	if &"blackfin_saint" in GameState.defeated_bosses:
		voyage_label.text = "BLACKFIN HUNT COMPLETE"
	elif hunt_accepted:
		voyage_label.text = "CONTRACT: BLACKFIN SAINT"
	else:
		voyage_label.text = "NO HUNT ACCEPTED"
	leave_button.disabled = not hunt_accepted


func _ensure_starting_inventory() -> void:
	if bool(GameState.story_flags.get("new_bedford_provisioned", false)):
		return
	var starting: Dictionary = _port_data().get("starting_inventory", {})
	for resource_id_variant: Variant in starting:
		var resource_id := String(resource_id_variant)
		GameState.inventory[resource_id] = (
			int(GameState.inventory.get(resource_id, 0))
			+ int(starting[resource_id])
		)
	GameState.story_flags["new_bedford_provisioned"] = true


func _show_pending_return_event() -> void:
	if not bool(
		GameState.story_flags.get(
			"first_mate_blackfin_warning_pending",
			false
		)
	):
		return
	GameState.story_flags["first_mate_blackfin_warning_pending"] = false
	GameState.story_flags["first_mate_blackfin_warning_seen"] = true
	_report(
		true,
		"Harrow: We killed a sick thing, Captain. "
		+ "Do not mistake its death for absolution."
	)
	SaveManager.save_game(&"blackfin_warning_seen")


func _connect_location_buttons() -> void:
	var mapping := {
		%TavernButton: &"tavern",
		%ShipyardButton: &"shipyard",
		%MarketButton: &"market",
		%DoctorButton: &"doctor",
		%ChurchButton: &"church",
		%HuntBoardButton: &"hunt_board",
	}
	for button_variant: Variant in mapping:
		var button := button_variant as Button
		var location_id: StringName = mapping[button_variant]
		button.pressed.connect(_on_location_pressed.bind(location_id))


func _load_data() -> void:
	var data := _port_data()
	if data.is_empty():
		return
	_locations = JSON_DATA_LOADER.index_records(
		data,
		"locations",
		["id", "name", "description", "actions"],
		DATA_PATH
	)
	_hireable_crew = JSON_DATA_LOADER.index_records(
		data,
		"hireable_crew",
		[
			"id",
			"name",
			"role",
			"health",
			"morale",
			"loyalty",
			"fear_resistance",
			"skill_level",
			"injury_state",
			"trauma",
			"status",
		],
		DATA_PATH
	)
	_upgrades = JSON_DATA_LOADER.index_records(
		data,
		"upgrades",
		["id", "name", "section_id", "max_health_bonus"],
		DATA_PATH
	)
	var crate_variant: Variant = data.get("supply_crate", {})
	if typeof(crate_variant) == TYPE_DICTIONARY:
		_supply_crate = crate_variant.duplicate(true)


func _find_action(action_id: StringName) -> Dictionary:
	for location_variant: Variant in _locations.values():
		var location: Dictionary = location_variant
		var actions_variant: Variant = location.get("actions", [])
		if typeof(actions_variant) != TYPE_ARRAY:
			continue
		for action_variant: Variant in actions_variant:
			if (
				typeof(action_variant) == TYPE_DICTIONARY
				and StringName(action_variant.get("id", "")) == action_id
			):
				return (action_variant as Dictionary).duplicate(true)
	return {}


func _port_data() -> Dictionary:
	return JSON_DATA_LOADER.load_versioned_object(
		DATA_PATH,
		DATA_SCHEMA_VERSION,
		[
			"port_id",
			"starting_inventory",
			"locations",
			"hireable_crew",
			"upgrades",
			"supply_crate",
		]
	)
