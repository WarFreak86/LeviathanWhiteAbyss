extends Control

@onready var ship: SailingShip = %PlayerShip
@onready var environment: SailingEnvironment = %SailingEnvironment
@onready var speed_label: Label = %SpeedLabel
@onready var heading_label: Label = %HeadingLabel
@onready var wind_label: Label = %WindLabel
@onready var hull_label: Label = %HullLabel
@onready var obsession_label: Label = %ObsessionLabel
@onready var depth_label: Label = %DepthLabel
@onready var crew_morale_label: Label = %CrewMoraleLabel
@onready var speed_bar: ProgressBar = %SpeedBar
@onready var instructions: Label = get_node(
	"ControlsPanel/HBox/Instructions"
)


func _ready() -> void:
	speed_bar.max_value = ship.max_forward_speed * 0.085
	instructions.text = (
		"  WASD Helm  •  Space Fire  •  X Cut Line  •  F7 Spawn Beast"
		if GameState.debug_mode
		else "  WASD Helm  •  Space Fire  •  X Cut Harpoon Line"
	)
	CrewManager.crew_morale_changed.connect(_on_crew_morale_changed)
	ObsessionManager.obsession_changed.connect(_on_obsession_changed)
	ObsessionManager.obsession_tier_changed.connect(_on_obsession_tier_changed)
	DepthManager.depth_tier_changed.connect(_on_depth_tier_changed)
	_refresh_crew_morale()
	_refresh_obsession()
	_refresh_depth()


func _process(_delta: float) -> void:
	speed_label.text = "Speed  %4.1f kn" % ship.get_speed_knots()
	heading_label.text = "Heading  %03d°" % int(round(ship.get_heading_degrees()))
	wind_label.text = "Wind  %s  %2.0f" % [
		environment.get_wind_cardinal(),
		environment.get_effective_wind_strength(),
	]
	speed_bar.value = ship.get_speed_knots()

	var hull := _get_hull_state()
	hull_label.text = "Hull  %d / %d" % [
		int(round(float(hull.get("current_health", 100.0)))),
		int(round(float(hull.get("max_health", 100.0)))),
	]


func _on_crew_morale_changed(_value: float, _state: StringName) -> void:
	_refresh_crew_morale()


func _refresh_crew_morale() -> void:
	crew_morale_label.text = "Crew  %d  %s  [R]" % [
		roundi(CrewManager.overall_morale),
		String(CrewManager.morale_state),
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
	obsession_label.text = "Obsession  %d  %s%s" % [
		GameState.obsession_value,
		String(GameState.obsession_tier),
		debug_hint,
	]


func _on_depth_tier_changed(_previous_tier: int, _new_tier: int) -> void:
	_refresh_depth()


func _refresh_depth() -> void:
	var debug_hint := "  < / >" if GameState.debug_mode else ""
	depth_label.text = "Depth  %d  %s%s" % [
		GameState.depth_tier,
		DepthManager.get_display_name(),
		debug_hint,
	]


func _get_hull_state() -> Dictionary:
	var sections: Dictionary = GameState.ship_state.get("sections", {})
	return sections.get(
		"hull",
		{"current_health": 100.0, "max_health": 100.0}
	)
