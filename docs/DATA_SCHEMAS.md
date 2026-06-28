# Data Schemas — Leviathan: The White Abyss

This document defines stable content schemas for Codex and future contributors.

Use lowercase snake_case IDs. Do not rename IDs once referenced by save data.

## 1. Captain Animation Schema

Path suggestion:

```text
data/animation/captain_animation_data.json
```

Example:

```json
{
  "character_id": "captain",
  "visual_variant": "captain_act_1",
  "scale_profile": "detailed_deck_sprite",
  "animations": {
    "idle": {
      "file": "assets/art/characters/captain/processed/captain_idle_clean.png",
      "frame_width": 128,
      "frame_height": 160,
      "frames": 4,
      "fps": 5,
      "loop": true,
      "pivot": {
        "x": 64,
        "y": 150
      }
    },
    "walk": {
      "file": "assets/art/characters/captain/processed/captain_walk_clean.png",
      "frame_width": 128,
      "frame_height": 160,
      "frames": 6,
      "fps": 8,
      "loop": true,
      "pivot": {
        "x": 64,
        "y": 150
      }
    },
    "attack_harpoon": {
      "file": "assets/art/characters/captain/processed/captain_attack_harpoon_clean.png",
      "frame_width": 192,
      "frame_height": 160,
      "frames": 6,
      "fps": 10,
      "loop": false,
      "pivot": {
        "x": 72,
        "y": 150
      },
      "active_hit_frames": [2, 3],
      "recovery_frames": [4, 5]
    }
  }
}
```

Required animation fields:
- `file`
- `frame_width`
- `frame_height`
- `frames`
- `fps`
- `loop`
- `pivot`

Optional combat fields:
- `active_hit_frames`
- `recovery_frames`
- `can_cancel_after_frame`

## 2. Captain Visual Variant Schema

Path suggestion:

```text
data/animation/captain_visual_variants.json
```

Example:

```json
{
  "id": "captain_act_1",
  "display_name": "Captain - Act I",
  "description": "Scarred but controlled. Coat mostly intact. Practical harpoon.",
  "obsession_min": 0,
  "act_min": 1,
  "sprite_metadata": "data/animation/captain_animation_data.json"
}
```

Variant IDs:
- `captain_act_1`
- `captain_act_2`
- `captain_act_3_possessed`
- `captain_act_4_ahab`
- `captain_diving_suit`

## 3. Crew Member Schema

Path suggestion:

```text
data/crew/crew_members.json
```

Example:

```json
{
  "id": "first_mate_harrow",
  "name": "Elias Harrow",
  "role": "first_mate",
  "health": 100,
  "morale": 80,
  "loyalty": 70,
  "fear_resistance": 65,
  "skill_level": 1,
  "injury_state": "healthy",
  "trauma": 0,
  "status": "active",
  "personal_event_chain": "harrow_warning_chain",
  "description": "A hard-eyed first mate who still believes a captain owes his crew survival."
}
```

Required fields:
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

Valid roles:
- `first_mate`
- `harpooner`
- `surgeon`
- `carpenter`
- `cook`
- `navigator`
- `gunner`
- `deckhand`

Valid injury states:
- `healthy`
- `wounded`
- `maimed`
- `infected`
- `dying`
- `dead`

Valid statuses:
- `active`
- `resting`
- `panicked`
- `injured`
- `missing`
- `mutinous`
- `dead`

## 4. Ship Section Schema

Path suggestion:

```text
data/ship/ship_sections.json
```

Example:

```json
{
  "id": "hull",
  "display_name": "Hull",
  "max_health": 200,
  "current_health": 200,
  "critical_threshold": 40,
  "repair_cost": {
    "wood": 5,
    "rope": 1
  },
  "damage_state": "intact",
  "status_effects": []
}
```

Required fields:
- `id`
- `display_name`
- `max_health`
- `current_health`
- `critical_threshold`
- `repair_cost`
- `damage_state`
- `status_effects`

Valid section IDs:
- `hull`
- `mast`
- `deck`
- `harpoon_platform`
- `cannons`
- `lower_hold`

Valid damage states:
- `intact`
- `damaged`
- `critical`
- `disabled`
- `destroyed`

Valid status effects:
- `fire`
- `flooding`
- `ice_buildup`
- `hull_rot`
- `curse_growth`
- `broken_rudder`
- `torn_sails`
- `infestation`

## 5. Enemy Schema

Path suggestion:

```text
data/enemies/enemies.json
```

Example:

```json
{
  "id": "hull_biter",
  "name": "Hull-Biter",
  "enemy_type": "sea_creature",
  "max_health": 35,
  "damage": 8,
  "movement_profile": "attach_to_ship",
  "attack_profile": "gnaw_hull",
  "weaknesses": ["cutting", "fire"],
  "depth_min": 0,
  "depth_max": 3,
  "obsession_behavior_modifier": "more_aggressive",
  "loot_table": "minor_sea_creature_loot",
  "description": "A small eyeless predator that clamps onto hull planks and chews through wet wood."
}
```

Required fields:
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
- `loot_table`

Valid enemy types:
- `sea_creature`
- `human`
- `hallucination`
- `parasite`
- `boss_minion`

## 6. Boss Schema

Path suggestion:

```text
data/bosses/bosses.json
```

Example:

```json
{
  "id": "blackfin_saint",
  "name": "Blackfin Saint",
  "act": 1,
  "region": "charted_waters",
  "max_health": 1200,
  "phases": [
    "tracking",
    "surface_fight",
    "deck_breach"
  ],
  "weak_points": [
    "eye",
    "torn_fin",
    "open_wound"
  ],
  "attacks": [
    "tail_slam",
    "dive_ram",
    "toxic_spray",
    "parasite_breach"
  ],
  "rewards": {
    "coin": 100,
    "whale_oil": 8,
    "bone": 4,
    "abyssal_tissue": 1
  },
  "depth_increase": 1,
  "obsession_gain": 18,
  "story_flags_on_defeat": [
    "blackfin_saint_defeated",
    "first_major_hunt_complete"
  ],
  "description": "A diseased whale-like horror whose black fin cuts through fog like a funeral blade."
}
```

Required fields:
- `id`
- `name`
- `act`
- `region`
- `max_health`
- `phases`
- `weak_points`
- `attacks`
- `rewards`
- `depth_increase`
- `obsession_gain`
- `story_flags_on_defeat`

## 7. Region Schema

Path suggestion:

```text
data/regions/regions.json
```

Example:

```json
{
  "id": "charted_waters",
  "display_name": "Charted Waters",
  "depth_tier": 0,
  "weather_profile": "cold_rain",
  "encounter_table": "charted_waters_encounters",
  "hazard_table": "charted_waters_hazards",
  "visual_palette": "charted_waters_palette",
  "music_profile": "low_maritime_dread",
  "port_access": ["new_bedford"],
  "description": "Gray working waters outside civilization, still natural enough for men to lie to themselves."
}
```

Required fields:
- `id`
- `display_name`
- `depth_tier`
- `weather_profile`
- `encounter_table`
- `hazard_table`
- `visual_palette`
- `music_profile`
- `port_access`

Region IDs:
- `charted_waters`
- `storm_belt`
- `island_glacial_maze`
- `old_blood_sea`
- `dead_zone`
- `white_abyss`

## 8. Item Schema

Path suggestion:

```text
data/items/items.json
```

Example:

```json
{
  "id": "whale_oil",
  "display_name": "Whale Oil",
  "item_type": "resource",
  "stackable": true,
  "max_stack": 999,
  "value": 5,
  "description": "Fuel, trade good, and the greasy lifeblood of the voyage."
}
```

Required fields:
- `id`
- `display_name`
- `item_type`
- `stackable`
- `value`
- `description`

Valid item types:
- `resource`
- `supply`
- `weapon`
- `upgrade_material`
- `quest_item`
- `cursed_relic`

## 9. Ship Upgrade Schema

Path suggestion:

```text
data/ship_upgrades/ship_upgrades.json
```

Example:

```json
{
  "id": "reinforced_oak_hull",
  "display_name": "Reinforced Oak Hull",
  "upgrade_type": "hull",
  "cost": {
    "coin": 120,
    "wood": 10,
    "iron": 4
  },
  "effects": {
    "hull_max_health_add": 50,
    "flooding_resistance_add": 0.1
  },
  "requirements": {
    "act_min": 1,
    "boss_defeated": null
  },
  "description": "Thick oak ribs and iron brackets. Not enough for the abyss, but enough to survive the first teeth."
}
```

Required fields:
- `id`
- `display_name`
- `upgrade_type`
- `cost`
- `effects`
- `requirements`
- `description`

Valid upgrade types:
- `hull`
- `mast`
- `deck`
- `harpoon`
- `cannon`
- `crew`
- `navigation`
- `forbidden`

## 10. Quest/Hunt Schema

Path suggestion:

```text
data/quests/hunts.json
```

Example:

```json
{
  "id": "hunt_blackfin_saint",
  "display_name": "Hunt: Blackfin Saint",
  "quest_type": "hunt",
  "act": 1,
  "region": "charted_waters",
  "target_boss": "blackfin_saint",
  "requirements": {
    "story_flags": ["ship_rebuilt"],
    "minimum_supplies": {
      "food": 5,
      "rope": 3
    }
  },
  "rewards_preview": {
    "coin": 100,
    "whale_oil": 8,
    "bone": 4
  },
  "obsession_gain_on_accept": 3,
  "obsession_gain_on_complete": 18,
  "description": "A black-finned horror has been seen circling wreckage beyond the gray shoals."
}
```

Required fields:
- `id`
- `display_name`
- `quest_type`
- `act`
- `region`
- `requirements`
- `description`

Valid quest types:
- `hunt`
- `rescue`
- `salvage`
- `crew`
- `story`
- `obsession`

## 11. Dialogue Schema

Path suggestion:

```text
data/dialogue/dialogue_events.json
```

Example:

```json
{
  "id": "first_mate_warning_after_blackfin",
  "speaker": "first_mate_harrow",
  "trigger": {
    "story_flags": ["blackfin_saint_defeated"],
    "obsession_min": 20
  },
  "lines": [
    {
      "speaker": "first_mate_harrow",
      "text": "That was no clean hunt, Captain. You smiled when it bled."
    },
    {
      "speaker": "captain",
      "text": "Then pray the next one bleeds more."
    }
  ],
  "effects": {
    "crew_morale": -3,
    "obsession": 2
  }
}
```

Required fields:
- `id`
- `speaker`
- `trigger`
- `lines`

Optional:
- `effects`
- `choices`
- `conditions`

## 12. Hallucination Event Schema

Path suggestion:

```text
data/events/hallucinations.json
```

Example:

```json
{
  "id": "false_white_fin",
  "type": "visual",
  "minimum_obsession_tier": "fevered",
  "minimum_depth_tier": 1,
  "duration": 3.5,
  "weight": 10,
  "cooldown": 120,
  "gameplay_impact": "none",
  "visual_effect": "white_fin_silhouette",
  "audio_effect": "distant_whale_call",
  "description": "A pale fin appears at the edge of vision, then vanishes when approached."
}
```

Required fields:
- `id`
- `type`
- `minimum_obsession_tier`
- `minimum_depth_tier`
- `duration`
- `weight`
- `cooldown`
- `gameplay_impact`

Valid types:
- `visual`
- `audio`
- `ui`
- `gameplay`
- `dialogue`
- `captain_overlay`

## 13. Obsession Tiers

Path:

```text
data/obsession/obsession_tiers.json
```

Each tier requires:

- `id`
- `display_name`
- `minimum`
- `combat_damage_modifier`
- `harpoon_cooldown_modifier`
- `crew_morale_drain_modifier`
- `hallucination_chance`
- `mutiny_risk_modifier`
- `captain_visual_variant`

Tier IDs are `rational`, `focused`, `fevered`, `possessed`, and `ahab`.
Chances and mutiny modifiers use a normalized `0.0`–`1.0` range. A cooldown
modifier below `1.0` represents a shorter cooldown.

## 14. Depth Tiers

Path:

```text
data/depth/depth_tiers.json
```

Each tier requires:

- `tier`
- `id`
- `display_name`
- `weather_intensity_modifier`
- `encounter_danger_modifier`
- `crew_morale_drain_modifier`
- `hallucination_chance_modifier`
- `map_distortion`
- `atmosphere_color`
- `fog_opacity`

Tier numbers are stable from `0` through `5`. Distortion and fog use a normalized
`0.0`–`1.0` range. Atmosphere colors use hexadecimal strings.

## 15. Ship Harpoon and Test Sea Beast

Paths:

```text
data/combat/ship_harpoon.json
data/enemies/sea_beasts.json
```

Harpoon weapons require projectile speed, impact damage, weak-point multiplier,
damage over time, cooldown, maximum line length, break tension, and minimum
damage tension. Sea beasts require health, movement, attack, retreat, and Depth
availability fields. IDs are stable and lowercase snake_case.

## 16. New Bedford Port

Path:

```text
data/ports/new_bedford.json
```

The port definition contains stable location/action IDs, starting inventory,
hireable crew records, upgrades, and a supply package. Transaction costs live
beside their action definitions. One-time provisioning is guarded by a story
flag rather than inferred from inventory contents.

## 17. Stable Starting Resource IDs

Core resources:
- `coin`
- `food`
- `medicine`
- `wood`
- `rope`
- `iron`
- `gunpowder`
- `whale_oil`
- `bone`
- `abyssal_tissue`
- `black_oil`
- `tainted_meat`

## 18. Save Compatibility Rule

Once a data ID appears in a save file, do not rename it. If a name must change, add migration support.

The vertical-slice save uses `save_version: 1` and explicitly stores GameState,
ship state, crew roster, inventory, story flags, defeated bosses, metadata,
accepted hunt, and a voyage-state-approved scene path. Unsupported versions are
rejected before live state is changed.
