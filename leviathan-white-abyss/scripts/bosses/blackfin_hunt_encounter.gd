class_name BlackfinHuntEncounter
extends Node2D

signal progression_changed(phase_id: StringName)
signal hunt_completed
signal sound_cue_requested(cue_id: StringName)

const DATA_PATH := "res://data/bosses/blackfin_saint.json"
const JSON_DATA_LOADER := preload("res://scripts/core/json_data_loader.gd")
const DATA_SCHEMA_VERSION := 1

@export var target_path: NodePath
@export var tracking_distance: float = 105.0
@export var allow_scene_transitions: bool = true

@onready var target: Node2D = get_node_or_null(target_path)
@onready var clues: Array[Node2D] = [
	%BloodTrail,
	%DeadFishPatch,
	%FalseLantern,
]
@onready var boss_container: Node2D = %BossContainer
@onready var phase_label: Label = %HuntPhaseLabel
@onready var detail_label: Label = %HuntDetailLabel
@onready var health_bar: ProgressBar = %BossHealthBar
@onready var impact_flash: ColorRect = %ImpactFlash

var definition: Dictionary = {}
var boss_scene: PackedScene = preload(
	"res://scenes/bosses/blackfin_saint.tscn"
)
var boss: BlackfinSaint
var phase: StringName = &"inactive"
var tracking_progress: int = 0
var _elapsed: float = 0.0
var _feedback_hold: float = 0.0
var _impact_tween: Tween


func _ready() -> void:
	_load_definition()
	_restore_encounter()


func _process(delta: float) -> void:
	_elapsed += delta
	_feedback_hold = maxf(_feedback_hold - delta, 0.0)
	if phase != &"tracking" or target == null:
		return
	_update_tracking_effects()
	for index: int in range(clues.size()):
		var clue := clues[index]
		if not clue.visible:
			continue
		if target.global_position.distance_to(clue.global_position) <= tracking_distance:
			_discover_clue(index)
			break
	if _feedback_hold <= 0.0:
		_update_tracking_guidance()


func is_hunt_active() -> bool:
	return phase in [
		&"tracking",
		&"surface_fight",
		&"deck_breach",
		&"final_harpoon",
	]


func can_return_to_port() -> bool:
	return phase in [&"inactive", &"defeated"]


func can_enter_deck() -> bool:
	return phase == &"deck_breach" or not is_hunt_active()


func complete_tracking_for_testing() -> void:
	if not OS.is_debug_build() or phase != &"tracking":
		return
	while tracking_progress < clues.size():
		_discover_clue(tracking_progress)


func get_boss() -> BlackfinSaint:
	return boss


func _restore_encounter() -> void:
	if &"blackfin_saint" in GameState.defeated_bosses:
		_set_phase(&"defeated")
		_show_victory()
		return
	if String(GameState.story_flags.get("active_hunt", "")) != "blackfin_saint":
		_set_phase(&"inactive")
		hide()
		return
	show()
	tracking_progress = clampi(
		int(GameState.story_flags.get("blackfin_tracking_progress", 0)),
		0,
		clues.size()
	)
	var saved_phase := StringName(
		GameState.story_flags.get("blackfin_phase", "tracking")
	)
	for index: int in range(clues.size()):
		clues[index].visible = index >= tracking_progress and saved_phase == &"tracking"
	match saved_phase:
		&"surface_fight", &"final_harpoon":
			_set_phase(saved_phase)
			_spawn_boss(saved_phase)
		&"deck_breach":
			_set_phase(&"deck_breach")
		_:
			_set_phase(&"tracking")


func _discover_clue(index: int) -> void:
	if index < 0 or index >= clues.size() or index != tracking_progress:
		return
	clues[index].hide()
	tracking_progress += 1
	GameState.story_flags["blackfin_tracking_progress"] = tracking_progress
	var clue_messages := [
		"Blood beads against the current.",
		"Dead fish turn silver-side up.",
		"The lantern burns where no ship sails.",
	]
	detail_label.text = clue_messages[index]
	_feedback_hold = 1.35
	sound_cue_requested.emit(StringName("tracking_clue_%d" % (index + 1)))
	if tracking_progress >= clues.size():
		_begin_surface_fight()
	else:
		phase_label.text = "TRACKING  %d/%d" % [
			tracking_progress,
			clues.size(),
		]


func _begin_surface_fight() -> void:
	_set_phase(&"surface_fight")
	GameState.story_flags["blackfin_phase"] = "surface_fight"
	if not SaveManager.autosave_before_boss(&"blackfin_saint"):
		detail_label.text = "AUTOSAVE FAILED: %s" % SaveManager.last_error_message
	_spawn_boss(&"surface_fight")


func _spawn_boss(start_phase: StringName) -> void:
	if is_instance_valid(boss) or target == null:
		return
	boss = boss_scene.instantiate() as BlackfinSaint
	boss_container.add_child(boss)
	boss.global_position = target.global_position + Vector2(0.0, -170.0)
	boss.boss_health_changed.connect(_on_boss_health_changed)
	boss.boss_phase_changed.connect(_on_boss_phase_changed)
	boss.boss_attack_telegraphed.connect(_on_boss_attack_telegraphed)
	boss.boss_attack_resolved.connect(_on_boss_attack_resolved)
	boss.boss_attack_avoided.connect(_on_boss_attack_avoided)
	boss.deck_breach_requested.connect(_on_deck_breach_requested)
	boss.boss_defeated.connect(_on_boss_defeated)
	boss.sound_cue_requested.connect(_on_sound_cue_requested)
	var saved_health := float(
		GameState.story_flags.get("blackfin_health", -1.0)
	)
	boss.configure(target, start_phase, saved_health)
	health_bar.max_value = boss.maximum_health
	health_bar.value = boss.current_health
	health_bar.show()


func _on_boss_health_changed(current: float, maximum: float) -> void:
	GameState.story_flags["blackfin_health"] = current
	health_bar.max_value = maximum
	health_bar.value = current
	detail_label.text = "BLACKFIN SAINT  %d/%d" % [
		roundi(current),
		roundi(maximum),
	]


func _on_boss_phase_changed(
	_boss_id: StringName,
	phase_id: StringName
) -> void:
	_set_phase(phase_id)


func _on_boss_attack_telegraphed(
	_attack_id: StringName,
	message: String
) -> void:
	detail_label.text = message


func _on_boss_attack_resolved(
	attack_id: StringName,
	section_id: StringName,
	damage: float
) -> void:
	detail_label.text = "%s HIT — %s loses %d" % [
		String(attack_id).replace("_", " ").to_upper(),
		String(section_id).replace("_", " ").to_upper(),
		roundi(damage),
	]
	_flash_impact()


func _on_boss_attack_avoided(attack_id: StringName) -> void:
	detail_label.text = "%s AVOIDED — keep moving." % (
		String(attack_id).replace("_", " ").to_upper()
	)


func _on_deck_breach_requested() -> void:
	GameState.story_flags["blackfin_phase"] = "deck_breach"
	GameState.story_flags["blackfin_deck_breach_active"] = true
	ShipManager.damage_section(&"deck", 16.0)
	_set_phase(&"deck_breach")
	if allow_scene_transitions:
		_change_to_deck_after_warning()


func _on_boss_defeated(_boss_id: StringName) -> void:
	if bool(GameState.story_flags.get("blackfin_rewards_claimed", false)):
		return
	GameState.story_flags["blackfin_rewards_claimed"] = true
	GameState.story_flags["blackfin_phase"] = "defeated"
	GameState.story_flags["active_hunt"] = ""
	for flag_variant: Variant in definition.get("story_flags_on_defeat", []):
		GameState.story_flags[String(flag_variant)] = true
	if &"blackfin_saint" not in GameState.defeated_bosses:
		GameState.defeated_bosses.append(&"blackfin_saint")
	var rewards: Dictionary = definition.get("rewards", {})
	for reward_id_variant: Variant in rewards:
		var reward_id := String(reward_id_variant)
		GameState.inventory[reward_id] = (
			int(GameState.inventory.get(reward_id, 0))
			+ int(rewards[reward_id])
		)
	ObsessionManager.adjust_obsession(int(definition.get("obsession_gain", 0)))
	DepthManager.adjust_depth_tier(int(definition.get("depth_increase", 0)))
	CrewManager.adjust_all_morale(
		float(definition.get("victory_morale_change", 0.0))
	)
	_set_phase(&"defeated")
	_show_victory()
	if not SaveManager.autosave_after_boss(&"blackfin_saint"):
		detail_label.text += "\nAUTOSAVE FAILED: %s" % SaveManager.last_error_message
	hunt_completed.emit()


func _set_phase(next_phase: StringName) -> void:
	phase = next_phase
	GameState.story_flags["blackfin_phase"] = String(phase)
	match phase:
		&"tracking":
			phase_label.text = "HUNT: FOLLOW THE SIGNS"
			detail_label.text = "Blood, dead fish, false lantern."
			health_bar.hide()
		&"surface_fight":
			phase_label.text = "BLACKFIN SAINT — SURFACE FIGHT"
		&"deck_breach":
			phase_label.text = "DECK BREACH"
			detail_label.text = "Parasites are over the rail."
		&"final_harpoon":
			phase_label.text = "FINAL HARPOON"
			detail_label.text = "Strike the exposed wound."
		&"defeated":
			phase_label.text = "THE FALSE SAINT IS DEAD"
		_:
			phase_label.text = ""
	progression_changed.emit(phase)


func _show_victory() -> void:
	show()
	health_bar.hide()
	var rewards: Dictionary = definition.get("rewards", {})
	detail_label.text = (
		"+%d coin  +%d oil  +%d bone  |  Return to New Bedford"
		% [
			int(rewards.get("coin", 0)),
			int(rewards.get("whale_oil", 0)),
			int(rewards.get("bone", 0)),
		]
	)


func _update_tracking_effects() -> void:
	for clue: Node2D in clues:
		if clue.visible:
			var pulse := 1.0 + sin(_elapsed * 3.2) * 0.08
			clue.scale = Vector2.ONE * pulse


func _update_tracking_guidance() -> void:
	if tracking_progress < 0 or tracking_progress >= clues.size():
		return
	var clue := clues[tracking_progress]
	var offset := clue.global_position - target.global_position
	var clue_names := ["BLOOD TRAIL", "DEAD FISH", "FALSE LANTERN"]
	detail_label.text = "NEXT SIGN: %s  %dm %s" % [
		clue_names[tracking_progress],
		roundi(offset.length()),
		_cardinal_direction(offset),
	]


func _cardinal_direction(offset: Vector2) -> String:
	if offset.is_zero_approx():
		return "HERE"
	var angle := fposmod(offset.angle() + PI * 0.125, TAU)
	var directions := ["E", "SE", "S", "SW", "W", "NW", "N", "NE"]
	return directions[int(floor(angle / (PI * 0.25))) % directions.size()]


func _flash_impact() -> void:
	if is_instance_valid(_impact_tween):
		_impact_tween.kill()
	impact_flash.color = Color(0.48, 0.06, 0.035, 0.22)
	impact_flash.show()
	_impact_tween = create_tween()
	_impact_tween.tween_property(
		impact_flash,
		"color",
		Color(0.48, 0.06, 0.035, 0.0),
		0.28
	)
	_impact_tween.finished.connect(impact_flash.hide)


func _change_to_deck_after_warning() -> void:
	await get_tree().create_timer(0.45).timeout
	if (
		is_inside_tree()
		and phase == &"deck_breach"
		and not GameState.voyage_failure_active
		and GameState.voyage_state == &"sailing"
	):
		GameState.change_voyage_state(&"deck", GameState.DECK_SCENE)


func _on_sound_cue_requested(cue_id: StringName) -> void:
	sound_cue_requested.emit(cue_id)


func _load_definition() -> void:
	definition = JSON_DATA_LOADER.load_versioned_object(
		DATA_PATH,
		DATA_SCHEMA_VERSION,
		[
			"id",
			"name",
			"act",
			"region",
			"max_health",
			"phases",
			"weak_points",
			"attacks",
			"rewards",
			"depth_increase",
			"obsession_gain",
			"story_flags_on_defeat",
		]
	)
