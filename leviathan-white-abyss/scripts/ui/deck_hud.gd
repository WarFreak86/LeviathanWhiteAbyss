extends Control

@export var captain_path: NodePath
@export var enemy_path: NodePath

@onready var captain: CaptainController = get_node(captain_path)
@onready var enemy: DeckEnemy = get_node(enemy_path)
@onready var captain_health_label: Label = %CaptainHealthLabel
@onready var deck_health_label: Label = %DeckHealthLabel
@onready var enemy_health_label: Label = %EnemyHealthLabel
@onready var objective_label: Label = %ObjectiveLabel
@onready var crew_morale_label: Label = %CrewMoraleLabel
@onready var obsession_label: Label = %ObsessionLabel
@onready var depth_label: Label = %DepthLabel


func _ready() -> void:
	captain.health_changed.connect(_on_captain_health_changed)
	captain.captain_died.connect(_on_captain_died)
	enemy.health_changed.connect(_on_enemy_health_changed)
	enemy.enemy_died.connect(_on_enemy_died)
	ShipManager.ship_snapshot_changed.connect(_on_ship_snapshot_changed)
	CrewManager.crew_morale_changed.connect(_on_crew_morale_changed)
	ObsessionManager.obsession_changed.connect(_on_obsession_changed)
	ObsessionManager.obsession_tier_changed.connect(_on_obsession_tier_changed)
	DepthManager.depth_tier_changed.connect(_on_depth_tier_changed)
	_refresh_all()


func _refresh_all() -> void:
	_on_captain_health_changed(captain.current_health, captain.maximum_health)
	_on_enemy_health_changed(enemy.current_health, enemy.maximum_health)
	_refresh_deck_health()
	_refresh_crew_morale()
	_refresh_obsession()
	_refresh_depth()


func _on_captain_health_changed(current: float, maximum: float) -> void:
	captain_health_label.text = "CAPTAIN  %d/%d" % [
		roundi(current),
		roundi(maximum),
	]


func _on_enemy_health_changed(current: float, maximum: float) -> void:
	enemy_health_label.text = "BOARDER  %d/%d" % [
		roundi(current),
		roundi(maximum),
	]


func _on_ship_snapshot_changed(_snapshot: Dictionary) -> void:
	_refresh_deck_health()


func _refresh_deck_health() -> void:
	var section := ShipManager.get_section(&"deck")
	if section.is_empty():
		return
	deck_health_label.text = "DECK  %d/%d  %s" % [
		roundi(float(section["current_health"])),
		roundi(float(section["max_health"])),
		String(section["damage_state"]).to_upper(),
	]


func _on_enemy_died() -> void:
	objective_label.text = "Boarder slain. Repair the deck before returning."
	enemy_health_label.modulate = Color(0.55, 0.58, 0.58)


func _on_captain_died() -> void:
	objective_label.text = "The captain has fallen."


func _on_crew_morale_changed(_value: float, _state: StringName) -> void:
	_refresh_crew_morale()


func _refresh_crew_morale() -> void:
	crew_morale_label.text = "CREW  %d  %s  [R]" % [
		roundi(CrewManager.overall_morale),
		String(CrewManager.morale_state).to_upper(),
	]


func _on_obsession_changed(_previous_value: int, _new_value: int) -> void:
	_refresh_obsession()


func _on_obsession_tier_changed(
	_previous_tier: StringName,
	_new_tier: StringName
) -> void:
	_refresh_obsession()


func _refresh_obsession() -> void:
	var debug_hint := "  [ / ]" if GameState.debug_mode else ""
	obsession_label.text = "OBSESSION  %d  %s%s" % [
		GameState.obsession_value,
		String(GameState.obsession_tier).to_upper(),
		debug_hint,
	]


func _on_depth_tier_changed(_previous_tier: int, _new_tier: int) -> void:
	_refresh_depth()


func _refresh_depth() -> void:
	depth_label.text = "DEPTH  %d  %s" % [
		GameState.depth_tier,
		DepthManager.get_display_name().to_upper(),
	]
