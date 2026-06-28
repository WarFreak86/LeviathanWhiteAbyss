extends Node

const PORT_SCENE := preload("res://scenes/ports/port.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	GameState.inventory.clear()
	GameState.story_flags.clear()
	ShipManager.reset_ship()
	CrewManager.reset_crew()
	ObsessionManager.reset_obsession()
	DepthManager.reset_depth()

	var port := PORT_SCENE.instantiate() as PortHub
	add_child(port)
	await get_tree().process_frame
	_check(GameState.voyage_state == &"port", "Port sets voyage context")
	_check(GameState.current_region == &"new_bedford", "Port sets region context")
	_check(
		bool(GameState.story_flags.get("new_bedford_provisioned", false)),
		"starting ledger is provisioned once"
	)
	_check(int(GameState.inventory.get("coin", 0)) == 100, "starts with 100 coin")
	_check(CrewManager.get_roster().size() == 6, "starting crew remains loaded")
	_check(not port.can_leave_port(), "cannot cast off without a hunt")
	_check(port.leave_button.disabled, "Cast Off begins disabled")

	var captain: CaptainController = port.get_node("Captain")
	_check(
		captain.animation_controller.animated_sprite.texture_filter
			== CanvasItem.TEXTURE_FILTER_NEAREST,
		"Port uses detailed nearest-filtered captain"
	)
	_check(not captain.is_physics_processing(), "Port captain is display-only")

	for location_id: StringName in [
		&"tavern",
		&"shipyard",
		&"market",
		&"doctor",
		&"church",
		&"hunt_board",
	]:
		port.select_location(location_id)
		_check(
			not port.location_title.text.is_empty(),
			"%s location opens" % location_id
		)

	port.select_location(&"tavern")
	_check(port.execute_action(&"view_crew"), "crew roster action succeeds")
	var roster_panel: PanelContainer = port.get_node("CrewRosterPanel/Panel")
	_check(roster_panel.visible, "crew roster becomes visible")
	roster_panel.hide()

	var crew_before := CrewManager.get_roster().size()
	var coin_before := int(GameState.inventory["coin"])
	_check(port.execute_action(&"hire_cook_mercer"), "placeholder cook hired")
	_check(
		CrewManager.get_roster().size() == crew_before + 1,
		"hired cook joins roster"
	)
	_check(
		CrewManager.get_member(&"cook_mercer").get("role", "") == "cook",
		"hired crew role preserved"
	)
	_check(
		int(GameState.inventory["coin"]) == coin_before - 25,
		"hiring consumes configured coin"
	)
	coin_before = int(GameState.inventory["coin"])
	_check(
		not port.execute_action(&"hire_cook_mercer"),
		"duplicate hire rejected"
	)
	_check(
		int(GameState.inventory["coin"]) == coin_before,
		"duplicate hire consumes no coin"
	)

	GameState.inventory["coin"] = 100
	var food_before := int(GameState.inventory["food"])
	_check(port.execute_action(&"buy_supplies"), "supply crate purchased")
	_check(
		int(GameState.inventory["food"]) == food_before + 5,
		"supply crate adds food"
	)
	_check(int(GameState.inventory["coin"]) == 88, "supplies cost 12 coin")
	GameState.inventory["coin"] = 0
	food_before = int(GameState.inventory["food"])
	_check(not port.execute_action(&"buy_supplies"), "poor purchase rejected")
	_check(
		int(GameState.inventory["food"]) == food_before,
		"rejected purchase adds no supplies"
	)

	ShipManager.damage_section(&"hull", 35.0)
	ShipManager.add_status(&"fire", &"deck")
	GameState.inventory["coin"] = 100
	_check(port.execute_action(&"repair_ship"), "shipyard repairs ship")
	var repaired_hull := ShipManager.get_section(&"hull")
	_check(
		is_equal_approx(
			float(repaired_hull["current_health"]),
			float(repaired_hull["max_health"])
		),
		"shipyard restores hull"
	)
	_check(
		ShipManager.get_active_statuses().is_empty(),
		"shipyard clears statuses"
	)
	coin_before = int(GameState.inventory["coin"])
	_check(not port.execute_action(&"repair_ship"), "needless repair rejected")
	_check(
		int(GameState.inventory["coin"]) == coin_before,
		"needless repair consumes no coin"
	)

	GameState.inventory["coin"] = 100
	var maximum_before := float(ShipManager.get_section(&"hull")["max_health"])
	_check(
		port.execute_action(&"buy_reinforced_hull"),
		"hull upgrade purchased"
	)
	_check(
		float(ShipManager.get_section(&"hull")["max_health"])
			== maximum_before + 25.0,
		"hull upgrade raises maximum health"
	)
	_check(
		ShipManager.has_upgrade(&"reinforced_oak_hull"),
		"installed upgrade tracked"
	)
	_check(
		"reinforced_oak_hull"
			in GameState.ship_state.get("installed_upgrades", []),
		"upgrade synchronized to GameState"
	)
	coin_before = int(GameState.inventory["coin"])
	_check(
		not port.execute_action(&"buy_reinforced_hull"),
		"duplicate upgrade rejected"
	)
	_check(
		int(GameState.inventory["coin"]) == coin_before,
		"duplicate upgrade consumes no coin"
	)

	CrewManager.damage_member(&"deckhand_orr", 30.0)
	GameState.inventory["coin"] = 100
	_check(port.execute_action(&"treat_crew"), "doctor treats injured crew")
	var treated := CrewManager.get_member(&"deckhand_orr")
	_check(is_equal_approx(float(treated["health"]), 100.0), "health restored")
	_check(treated["injury_state"] == "healthy", "injury cleared")

	ObsessionManager.set_obsession(30, false)
	CrewManager.adjust_all_morale(-10.0)
	var morale_before := CrewManager.overall_morale
	GameState.inventory["coin"] = 100
	_check(port.execute_action(&"accept_counsel"), "church counsel accepted")
	_check(GameState.obsession_value == 20, "counsel lowers Obsession")
	_check(CrewManager.overall_morale > morale_before, "counsel raises morale")

	_check(
		port.execute_action(&"accept_blackfin_hunt"),
		"Blackfin Hunt accepted"
	)
	_check(port.can_leave_port(), "accepted hunt unlocks cast off")
	_check(not port.leave_button.disabled, "Cast Off button enabled")
	_check(
		GameState.story_flags.get("active_hunt", "") == "blackfin_saint",
		"stable active hunt ID stored"
	)
	_check(
		not port.execute_action(&"accept_blackfin_hunt"),
		"duplicate hunt acceptance rejected"
	)

	var provisioned_inventory := GameState.inventory.duplicate(true)
	port._ensure_starting_inventory()
	_check(
		GameState.inventory == provisioned_inventory,
		"starting inventory cannot be granted twice"
	)
	_check(not port.ledger_label.text.is_empty(), "port ledger populated")
	_check(not port.voyage_label.text.is_empty(), "voyage status populated")

	if _failures.is_empty():
		print("PORT_PHASE12_SMOKE_TEST: PASS")
		get_tree().quit(0)
		return
	for failure in _failures:
		push_error("PORT_PHASE12_SMOKE_TEST: %s" % failure)
	get_tree().quit(1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
