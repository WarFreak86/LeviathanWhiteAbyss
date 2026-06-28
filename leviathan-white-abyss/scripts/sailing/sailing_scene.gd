extends Node2D

const TEST_SEA_BEAST_SCENE := preload(
	"res://scenes/combat/test_sea_beast.tscn"
)

@export_range(0.0, 100.0, 1.0) var collision_hull_damage: float = 12.0

@onready var player_ship: SailingShip = %PlayerShip
@onready var sailing_environment: SailingEnvironment = %SailingEnvironment
@onready var harpoon_cannon: HarpoonCannon = %HarpoonCannon
@onready var sea_beasts: Node2D = %SeaBeasts
@onready var blackfin_encounter: BlackfinHuntEncounter = %BlackfinHuntEncounter
@onready var deck_button: Button = get_node(
	"Interface/SailingHUD/ControlsPanel/HBox/DeckButton"
)
@onready var port_button: Button = get_node(
	"Interface/SailingHUD/ControlsPanel/HBox/PortButton"
)


func _ready() -> void:
	GameState.set_voyage_context(&"sailing")
	ShipManager.ensure_initialized()
	player_ship.hazard_collided.connect(_on_hazard_collided)
	ShipManager.ship_section_state_changed.connect(_on_section_state_changed)
	ShipManager.ship_section_damaged.connect(_on_section_health_changed)
	ShipManager.ship_section_repaired.connect(_on_section_health_changed)
	ShipManager.ship_sunk.connect(_on_ship_sunk)
	DepthManager.depth_modifiers_changed.connect(_on_depth_modifiers_changed)
	blackfin_encounter.progression_changed.connect(
		_on_blackfin_progression_changed
	)
	blackfin_encounter.hunt_completed.connect(_on_blackfin_hunt_completed)
	_apply_mast_condition()
	_apply_depth_weather()
	_refresh_hunt_navigation()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).echo:
		return
	if event.is_action_pressed("sailing_fire_harpoon"):
		harpoon_cannon.try_fire()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("sailing_cut_harpoon_line"):
		harpoon_cannon.cut_line()
		get_viewport().set_input_as_handled()
	elif (
		GameState.debug_mode
		and event.is_action_pressed("debug_spawn_sea_beast")
	):
		spawn_test_sea_beast()
		get_viewport().set_input_as_handled()


func spawn_test_sea_beast() -> TestSeaBeast:
	for existing: Node in sea_beasts.get_children():
		if existing is TestSeaBeast and not (existing as TestSeaBeast).is_inactive():
			return existing as TestSeaBeast
	var beast := TEST_SEA_BEAST_SCENE.instantiate() as TestSeaBeast
	sea_beasts.add_child(beast)
	beast.global_position = player_ship.global_position + Vector2(0.0, -240.0)
	return beast


func _on_hazard_collided(_collider: Node) -> void:
	ShipManager.damage_section(&"hull", collision_hull_damage)


func _on_section_state_changed(
	section_id: StringName,
	_previous_state: StringName,
	_new_state: StringName
) -> void:
	if section_id == &"mast":
		_apply_mast_condition()


func _on_section_health_changed(section_id: StringName, _amount: float) -> void:
	if section_id == &"mast":
		_apply_mast_condition()


func _apply_mast_condition() -> void:
	var mast := ShipManager.get_section(&"mast")
	if mast.is_empty():
		return
	var health_ratio := (
		float(mast["current_health"])
		/ maxf(float(mast["max_health"]), 1.0)
	)
	player_ship.set_mast_condition(
		health_ratio,
		not ShipManager.is_section_operational(&"mast")
	)


func _on_depth_modifiers_changed(_modifiers: Dictionary) -> void:
	_apply_depth_weather()


func _apply_depth_weather() -> void:
	sailing_environment.set_depth_weather_intensity(
		DepthManager.get_weather_intensity_modifier()
	)


func _on_deck_pressed() -> void:
	if not blackfin_encounter.can_enter_deck():
		return
	GameState.change_voyage_state(&"deck", GameState.DECK_SCENE)


func _on_port_pressed() -> void:
	if not blackfin_encounter.can_return_to_port():
		return
	GameState.change_voyage_state(&"port", GameState.PORT_SCENE)


func _on_ship_sunk() -> void:
	player_ship.velocity = Vector2.ZERO
	player_ship.set_physics_process(false)
	GameState.begin_voyage_failure(
		&"ship_sunk",
		"The hull has failed and the voyage is over. "
		+ "This is temporary vertical-slice failure handling."
	)


func _on_blackfin_progression_changed(_phase_id: StringName) -> void:
	_refresh_hunt_navigation()


func _on_blackfin_hunt_completed() -> void:
	_refresh_hunt_navigation()


func _refresh_hunt_navigation() -> void:
	deck_button.disabled = not blackfin_encounter.can_enter_deck()
	port_button.disabled = not blackfin_encounter.can_return_to_port()
	deck_button.tooltip_text = (
		"Deck access is locked while the hunt is active."
		if deck_button.disabled
		else "Go to the deck."
	)
	port_button.tooltip_text = (
		"The hunt must be finished before returning."
		if port_button.disabled
		else "Return to New Bedford."
	)
	port_button.text = (
		"Return to Port"
		if blackfin_encounter.phase == &"defeated"
		else "Port"
	)
