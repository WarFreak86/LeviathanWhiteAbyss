# Technical Architecture — Leviathan: The White Abyss

## 1. Assumed Stack

Default assumption:
- Engine: Godot 4.x
- Language: GDScript
- Art: Pixel art sprites and tilemaps
- Data: JSON or Godot Resources
- Target: Desktop first, controller support later

If the actual repo uses another stack, adapt the architecture to the existing structure.

## 2. Architecture Goals

The codebase should be:

- Modular
- Data-driven
- Easy for Codex to modify safely
- Organized by gameplay domain
- Friendly to debugging
- Built around a vertical slice first
- Ready to integrate detailed character sprites

Avoid:
- Giant manager scripts
- Hardcoded boss logic inside generic systems
- UI logic mixed deeply into gameplay logic
- Hidden dependencies
- Unclear signal chains
- Huge one-pass rewrites
- Hardcoded animation frame sizes in gameplay scripts

## 3. Recommended Folder Structure

```text
assets/
  art/
    characters/
      captain/
        reference/
        source/
        spritesheets/
        processed/
        metadata/
    crew/
    monsters/
    ships/
    environments/
    ui/
    effects/
  audio/
    music/
    sfx/
    ambience/
  fonts/

data/
  crew/
  enemies/
  bosses/
  items/
  ship_upgrades/
  quests/
  dialogue/
  regions/
  events/
  animation/

scenes/
  core/
  sailing/
  deck/
  underwater/
  ui/
  ports/
  bosses/
  encounters/
  characters/
    captain/

scripts/
  core/
  systems/
    ship/
    crew/
    obsession/
    depth/
    inventory/
    encounter/
    dialogue/
  combat/
  sailing/
  deck/
  underwater/
  ui/
  save/
  animation/
  characters/
  debug/

docs/
  design/
  art/
  production/
  balancing/
  testing/
```

## 4. Global State Strategy

Use autoloads carefully.

Recommended autoloads:

### GameState

Central state snapshot and story progression tracker.

Should store:
- Act
- Region
- Voyage state
- Story flags
- Current Depth
- Current Obsession
- Bosses defeated
- Save metadata

Should not:
- Control all gameplay directly
- Contain boss AI
- Contain UI logic
- Become a dumping ground

### SaveManager

Handles:
- Save file creation
- Save file loading
- Autosaves
- Save versioning
- Migration helpers

### InventoryManager

Handles:
- Resources
- Items
- Supplies
- Loot
- Upgrade materials

Optional autoloads if the project benefits from them:
- ShipManager
- CrewManager
- ObsessionManager
- DepthManager
- EncounterManager

If these are scene-local at first, that is acceptable. Move to autoload only when cross-scene persistence requires it.

## 5. Scene Architecture

### Main Scene

Responsible for:
- Bootstrapping
- Loading current mode
- Global pause
- Scene transitions

### Sailing Scene

Contains:
- Ship controller
- Ocean region
- Weather controller
- Encounter spawner
- Sailing HUD
- Harpoon platform
- Sea hazards

### Deck Scene

Contains:
- Captain controller
- Deck layout
- Crew actors
- Enemy actors
- Repair points
- Ship event triggers
- Deck HUD

### Captain Scene

Recommended path:

```text
scenes/characters/captain/captain.tscn
```

Suggested node tree:

```text
CaptainCharacterBody2D
  AnimatedSprite2D
  CollisionShape2D
  Hurtbox
    CollisionShape2D
  AttackHitbox
    CollisionShape2D
  InteractionArea
    CollisionShape2D
```

Scripts:
```text
scripts/characters/captain_controller.gd
scripts/animation/captain_animation_controller.gd
```

The Captain scene should be reusable in:
- Deck combat
- Port scenes
- Mutiny scenes
- Final underwater variant later

### Port Scene

Contains:
- Interactable port locations
- Upgrade UI
- Crew hiring UI
- Supply shop UI
- Quest/hunt board
- Narrative events
- Optional captain display actor

### Underwater Scene

Contains:
- Diver controller
- Oxygen/pressure systems
- Lantern system
- Underwater enemies
- Tether/harpoon mechanics
- Abyssal visual effects

## 6. Signal Architecture

Use signals for cross-system events.

Recommended signals:

### Ship

- `ship_section_damaged(section_id, amount)`
- `ship_section_repaired(section_id, amount)`
- `ship_status_added(status_id)`
- `ship_status_removed(status_id)`
- `ship_sunk()`

### Crew

- `crew_member_injured(crew_id, injury_id)`
- `crew_member_died(crew_id)`
- `crew_morale_changed(new_value)`
- `crew_status_changed(crew_id, status_id)`
- `mutiny_risk_changed(new_value)`
- `mutiny_started()`

### Obsession

- `obsession_changed(new_value)`
- `obsession_tier_changed(old_tier, new_tier)`
- `hallucination_triggered(hallucination_id)`
- `captain_obsession_visual_changed(variant_id)`

### Depth

- `depth_changed(new_value)`
- `depth_tier_changed(old_tier, new_tier)`
- `reality_distortion_changed(intensity)`

### Boss

- `boss_phase_changed(boss_id, phase_id)`
- `boss_weak_point_exposed(weak_point_id)`
- `boss_defeated(boss_id)`

### Animation

- `captain_animation_started(animation_id)`
- `captain_animation_finished(animation_id)`
- `captain_attack_hitbox_enabled(attack_id)`
- `captain_attack_hitbox_disabled(attack_id)`

## 7. Data Model

### Captain Animation

Fields:
- `animation_id`
- `file`
- `frame_width`
- `frame_height`
- `frames`
- `fps`
- `loop`
- `pivot`
- `active_hit_frames`
- `recovery_frames`

### Ship Section

Fields:
- `id`
- `display_name`
- `max_health`
- `current_health`
- `critical_threshold`
- `repair_resource_cost`
- `damage_state`
- `status_effects`

### Crew Member

Fields:
- `id`
- `name`
- `role`
- `health`
- `morale`
- `loyalty`
- `fear_resistance`
- `skill_level`
- `injury_state`
- `trauma`
- `status`
- `personal_event_chain`

### Enemy

Fields:
- `id`
- `name`
- `enemy_type`
- `max_health`
- `damage`
- `movement_profile`
- `attack_profile`
- `weaknesses`
- `depth_min`
- `depth_max`
- `obsession_behavior_modifier`
- `loot_table`

### Boss

Fields:
- `id`
- `name`
- `act`
- `region`
- `phases`
- `weak_points`
- `attacks`
- `rewards`
- `depth_increase`
- `obsession_gain`
- `story_flags_on_defeat`

### Region

Fields:
- `id`
- `display_name`
- `depth_tier`
- `weather_profile`
- `encounter_table`
- `hazard_table`
- `visual_palette`
- `music_profile`
- `port_access`

## 8. Save Data

Save data should be explicit and versioned.

Recommended root fields:

```json
{
  "save_version": 1,
  "timestamp": "",
  "game_state": {},
  "ship_state": {},
  "crew_roster": [],
  "inventory": {},
  "story_flags": {},
  "defeated_bosses": [],
  "current_scene": "",
  "current_region": "",
  "captain_visual_variant": "captain_act_1"
}
```

### Save Rules

Autosave:
- On leaving port
- On entering major region
- Before major boss
- After major boss
- After crew death
- After mutiny result
- After Depth tier increase
- After major Obsession tier increase

Manual save:
- At port only, at least early in development

## 9. Debug Tools

Keep useful debug tools available during development.

Suggested debug panel:
- Increase/decrease Obsession
- Increase/decrease Depth
- Damage ship section
- Repair ship section
- Spawn test enemy
- Spawn test boss
- Kill/injure crew member
- Trigger morale event
- Trigger hallucination
- Force boss phase
- Save/load test
- Switch captain animation
- Switch captain visual variant
- Toggle attack hitbox display

Debug controls should be disabled in release builds.

## 10. Performance Rules

For 2D pixel art:
- Avoid excessive particles.
- Pool repeated projectiles and effects.
- Avoid spawning hundreds of separate nodes for rain if shader/particle solution is better.
- Keep boss sprites segmented only where needed.
- Use tilemaps for environment.
- Avoid per-frame expensive searches.
- Avoid unnecessary physics bodies.
- Keep detailed sprite texture sizes reasonable.
- Do not load every future captain variant at once unless needed.

## 11. Input Rules

Support keyboard/mouse first. Plan controller later.

Actions:
- Move
- Aim
- Attack
- Heavy attack
- Dodge
- Interact
- Fire harpoon
- Fire cannon
- Cut line
- Assign crew
- Open map
- Open inventory
- Pause

Use Godot Input Map, not hardcoded key checks everywhere.

## 12. UI Architecture

Separate gameplay data from UI display.

Preferred:
- Managers emit signals.
- UI listens and updates.
- UI does not calculate gameplay outcomes.

HUDs:
- SailingHUD
- DeckHUD
- PortHUD
- UnderwaterHUD
- DebugHUD

## 13. Animation Architecture

Animation should be data-aware.

Captain animation controller should:
- Load animation metadata if available.
- Play named animations.
- Emit animation started/finished signals.
- Enable/disable attack hitbox on active frames.
- Support future visual variants.
- Avoid gameplay code directly manipulating sprite frames.

Suggested states:
- idle
- walk
- attack_harpoon
- hurt
- death
- interact
- repair
- dodge
- command
- obsession_idle

## 14. Boss Architecture

Use a phase controller.

Boss base should support:
- Current phase
- Phase transitions
- Attack cooldowns
- Telegraph state
- Weak-point exposure
- Damage intake rules
- Rewards
- Death event

Avoid writing every boss as a totally unrelated script if shared behavior exists.

## 15. Hallucination Architecture

Hallucinations should be event-based.

Hallucination event fields:
- `id`
- `type`
- `minimum_obsession_tier`
- `minimum_depth_tier`
- `duration`
- `weight`
- `cooldown`
- `gameplay_impact`
- `visual_effect`
- `audio_effect`

Types:
- Visual
- Audio
- UI
- Gameplay
- Dialogue
- CaptainOverlay

Hallucinations should not trigger constantly. Use cooldowns.

## 16. Build Order

Technical build order:

1. Project skeleton
2. GameState
3. Sailing movement
4. Ship section data
5. Ship damage UI
6. Deck scene
7. Captain controller
8. Detailed captain sprite import
9. Captain animation state machine
10. Repair interactions
11. Basic enemy
12. Harpoon weapon
13. Test sea beast
14. Crew roster
15. Morale system
16. Obsession system
17. Depth system
18. Port scene
19. Save/load
20. Blackfin Saint boss
21. Vertical slice polish

## 17. Codex Safety Rules

When Codex modifies the project:

- Inspect existing files first.
- Preserve current architecture.
- Make the smallest useful change.
- Do not silently rename public IDs.
- Do not delete content unless requested.
- Keep changes compilable.
- Add comments for new systems.
- Include a test path.
- Do not import raw AI sheets without checking transparency and frame consistency.

## 18. Definition of Technical Done

A feature is technically done when:

- It runs without console errors.
- It is connected to the proper scene.
- It can be tested through UI, debug controls, or gameplay.
- It does not break save data.
- It follows naming conventions.
- It has no obvious placeholder TODO blocking normal use.
- It is documented if it adds a new system.
- Sprite assets have verified transparency and import settings if art was added.
