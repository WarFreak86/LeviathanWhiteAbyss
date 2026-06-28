extends Node2D

const BLACKFIN_PARASITE_SCENE := preload(
	"res://scenes/deck/blackfin_parasite.tscn"
)

@export var allow_scene_transitions: bool = true

@onready var captain: CaptainController = %Captain
@onready var enemy: DeckEnemy = %DeckEnemy
@onready var return_button: Button = %ReturnButton
@onready var objective_label: Label = %ObjectiveLabel
@onready var enemy_health_label: Label = %EnemyHealthLabel
@onready var controls_label: Label = get_node(
	"Interface/DeckHUD/ControlsPanel/HBox/Controls"
)

var _parasites: Array[DeckEnemy] = []
var _remaining_parasites: int = 0
var _blackfin_breach_active: bool = false


func _ready() -> void:
	GameState.set_voyage_context(&"deck")
	ShipManager.ensure_initialized()
	controls_label.text = (
		"  WASD Move  •  Space Harpoon  •  Shift Dodge  •  E Repair  •  F6 Damage Deck"
		if GameState.debug_mode
		else "  WASD Move  •  Space Harpoon  •  Shift Dodge  •  E Repair"
	)
	captain.captain_died.connect(_on_captain_died)
	ShipManager.ship_sunk.connect(_on_ship_sunk)
	_blackfin_breach_active = bool(
		GameState.story_flags.get("blackfin_deck_breach_active", false)
	)
	if _blackfin_breach_active:
		_begin_blackfin_breach()


func _on_return_to_sailing_pressed() -> void:
	if GameState.voyage_failure_active:
		return
	if _blackfin_breach_active and _remaining_parasites > 0:
		objective_label.text = "Kill every parasite before returning to the gun."
		return
	if not allow_scene_transitions:
		_prepare_final_harpoon_return()
		return
	objective_label.text = "Back to the gun. The wound is open."
	await get_tree().create_timer(0.25).timeout
	if (
		is_inside_tree()
		and not GameState.voyage_failure_active
		and GameState.voyage_state == &"deck"
	):
		_prepare_final_harpoon_return()
		GameState.change_voyage_state(&"sailing", GameState.SAILING_SCENE)


func _unhandled_input(event: InputEvent) -> void:
	if not GameState.debug_mode:
		return
	if event is InputEventKey and (event as InputEventKey).echo:
		return
	if event.is_action_pressed("debug_damage_deck"):
		ShipManager.damage_section(&"deck", 25.0)


func _on_captain_died() -> void:
	_enter_failure(
		&"captain_dead",
		"The captain has fallen on the deck. "
		+ "This is temporary vertical-slice failure handling."
	)


func _on_ship_sunk() -> void:
	_enter_failure(
		&"ship_sunk",
		"The Leviathan has gone beneath the waves. "
		+ "This is temporary vertical-slice failure handling."
	)


func _enter_failure(failure_id: StringName, message: String) -> void:
	captain.velocity = Vector2.ZERO
	captain.set_physics_process(false)
	enemy.velocity = Vector2.ZERO
	enemy.set_physics_process(false)
	for parasite: DeckEnemy in _parasites:
		if is_instance_valid(parasite):
			parasite.velocity = Vector2.ZERO
			parasite.set_physics_process(false)
	return_button.disabled = true
	GameState.begin_voyage_failure(failure_id, message)


func get_remaining_parasites() -> int:
	return _remaining_parasites


func defeat_parasites_for_testing() -> void:
	if not OS.is_debug_build():
		return
	for parasite: DeckEnemy in _parasites:
		if is_instance_valid(parasite):
			parasite.take_damage(999.0)


func _begin_blackfin_breach() -> void:
	enemy.set_physics_process(false)
	enemy.collision_layer = 0
	enemy.collision_mask = 0
	enemy.get_node("Hurtbox").collision_layer = 0
	enemy.hide()
	return_button.disabled = true
	return_button.text = "Return to Harpoon"
	objective_label.text = (
		"Saint's leeches are over the rail. Kill all three."
	)
	enemy_health_label.text = "PARASITES  3"
	if not bool(GameState.story_flags.get("blackfin_crew_panicked", false)):
		var panicked := CrewManager.panic_members(2)
		GameState.story_flags["blackfin_crew_panicked"] = true
		GameState.story_flags["blackfin_panicked_crew"] = (
			Array(panicked).map(func(id: StringName) -> String: return String(id))
		)
	var spawn_positions := [
		Vector2(165, 150),
		Vector2(315, 125),
		Vector2(520, 210),
	]
	for spawn_position: Vector2 in spawn_positions:
		var parasite := BLACKFIN_PARASITE_SCENE.instantiate() as DeckEnemy
		add_child(parasite)
		parasite.global_position = spawn_position
		parasite.enemy_died.connect(_on_parasite_died)
		_parasites.append(parasite)
	_remaining_parasites = _parasites.size()


func _on_parasite_died() -> void:
	_remaining_parasites = maxi(_remaining_parasites - 1, 0)
	if _remaining_parasites > 0:
		objective_label.text = "Parasites remaining: %d" % _remaining_parasites
		enemy_health_label.text = "PARASITES  %d" % _remaining_parasites
		return
	return_button.disabled = false
	enemy_health_label.text = "PARASITES  0"
	enemy_health_label.modulate = Color(0.55, 0.58, 0.58)
	objective_label.text = (
		"The deck is clear. Return to the gun for the final harpoon."
	)


func _prepare_final_harpoon_return() -> void:
	if not _blackfin_breach_active:
		return
	GameState.story_flags["blackfin_deck_breach_active"] = false
	GameState.story_flags["blackfin_phase"] = "final_harpoon"
