# AGENTS.md — Codex Operating Instructions for Leviathan: The White Abyss

## Project Identity

**Project Name:** Leviathan: The White Abyss  
**Genre:** 2D pixel-art seafaring survival-horror / action-RPG  
**Tone:** 19th-century maritime grime, gothic dread, cosmic horror, doomed revenge tragedy  
**Core Fantasy:** The player is a scarred whaling captain dragging ship, crew, and soul into the abyss to kill an impossible pale leviathan.

This project is not a clean pirate adventure. It is a dirty, cold, violent, survival-horror revenge voyage.

## Current Art Direction Update

The protagonist should now follow the **rugged detailed whaling captain** direction:

- Older weathered captain / harpooner.
- Thick gray beard and mustache.
- Scarred, tired, stern face.
- Dark knit cap.
- Long worn navy-blue coat.
- Tan fur/shearling collar.
- Dark ribbed sweater.
- Brown belt with pouch.
- Muddy olive/brown trousers.
- Heavy dark boots.
- Long whaling harpoon.
- Grim, realistic, detailed pixel-art shading.

This character style is now the official captain direction. Do not revert to tiny chibi, generic pirate, cartoon sailor, or simplified placeholder style unless explicitly asked.

## Codex Prime Directive

When working on this project, prioritize:

1. **Small, contained, testable changes.**
2. **Readable, modular code.**
3. **Data-driven systems where practical.**
4. **Pixel-art readability over visual noise.**
5. **Ship, crew, Obsession, and Depth as the central experience.**
6. **The rugged detailed captain style as the protagonist baseline.**

Do not build huge systems in one pass. Do not rewrite unrelated files. Do not add speculative features unless requested.

## Recommended Engine Assumption

Unless the repo proves otherwise, assume the project is built in **Godot 4.x** using **GDScript** for a 2D pixel-art game.

If the existing repo uses a different engine or framework, adapt these instructions to the existing stack.

## Design Pillars

### 1. The Ship Is the Body

The ship is the player’s home, health bar, weapon, base, and coffin.

Ship systems should include:
- Hull integrity
- Mast condition
- Deck condition
- Harpoon platform condition
- Cannon condition
- Lower hold condition
- Fire
- Flooding
- Crew assignments
- Repair pressure
- Persistent voyage damage

### 2. Obsession Is Power and Poison

Obsession should tempt the player.

Higher Obsession should grant:
- Stronger melee damage
- Better harpoon performance
- Faster combat rhythm
- Weak-point perception
- Fear resistance
- Brutal special abilities

Higher Obsession should also cause:
- Hallucinations
- Crew morale decay
- Mutiny risk
- False UI cues
- Stronger monster attraction
- Darker dialogue options
- Ending consequences
- Visual degradation of the captain sprite over acts

### 3. Depth Changes Reality

Depth is world progression into the unnatural.

Higher Depth should affect:
- Weather
- Enemy danger
- Navigation reliability
- Hallucination frequency
- Crew sanity
- Audio/visual atmosphere
- Boss availability
- Story events

### 4. Combat Is Heavy and Desperate

Combat should not feel like a lightweight arcade shooter.

Ship movement should feel heavy. Harpoons should feel committed. Boss attacks should be clearly telegraphed but punishing. Deck combat should feel brutal, close-quarters, and physically grounded.

### 5. Pixel Art Should Be Beautifully Ugly

The visuals should emphasize:
- Tar-black shadows
- Salt-stained wood
- Rain
- Pale leviathan flesh
- Rusted iron
- Whale blood on gray water
- Lantern glow
- Huge monster silhouettes
- Tiny human fragility
- Detailed but readable character sprites

## Protagonist Sprite Standard

The captain is no longer planned as a 32x48-only placeholder.

Recommended final scale:

```text
Idle/Walk frame: 96x128 or 128x160
Attack frame: 160x128, 192x128, or wider if the harpoon would clip
Pivot/origin: bottom center at the boots
Direction: side-view or 3/4 side-view for deck combat
```

Use the smaller 32x48 sprite only as a temporary placeholder if needed. It should be replaced by the detailed captain sprite as soon as animation/import is ready.

## Core Loop

The core loop is:

1. Return to port.
2. Repair ship.
3. Hire, heal, or replace crew.
4. Buy supplies.
5. Upgrade vessel.
6. Choose hunt or destination.
7. Sail into danger.
8. Manage weather, monsters, crew, and resources.
9. Track target.
10. Fight beast or survive event.
11. Harvest rewards or discover story clues.
12. Decide whether to return or push deeper.
13. Obsession grows.
14. Depth increases.
15. Consequences escalate.

Any feature that does not support this loop should be questioned.

## Scope Rules

### Always Prefer Vertical Slice First

The first major playable goal should be:

**The Blackfin Hunt vertical slice**

It should include:
- One port hub
- One ocean region
- Sailing movement
- Ship damage
- Basic crew morale
- Basic Obsession meter
- Basic Depth meter
- Harpoon combat
- One boss with phases
- Return-to-port reward loop
- Save/load
- Detailed captain sprite integration for deck/port scenes

### Avoid Full-Game Sprawl

Do not implement all Acts at once. Do not add all bosses at once. Do not create dozens of enemies before the main loop works.

## Coding Standards

### General

- Keep scripts short and focused.
- Prefer composition over giant inheritance trees.
- Use typed GDScript where possible.
- Use clear names.
- Avoid hardcoded magic numbers when values should be tuned.
- Expose tuning variables for designers.
- Add comments only where logic is non-obvious.
- Do not leave broken debug code in production paths.
- Use consistent formatting.

### Godot-Specific

- Use autoloads for global state managers only when justified.
- Avoid putting too much logic in `_process`.
- Use signals for cross-system events.
- Keep UI updates separated from gameplay calculations.
- Use resources or JSON for data-driven content.
- Do not create circular dependencies between managers.
- Prefer scene composition for bosses and encounters.
- Set pixel-art textures to nearest-neighbor filtering.
- Disable mipmaps on character sprites.
- Keep frame dimensions consistent per animation sheet.

## Recommended Folder Structure

```text
assets/
  art/
    characters/
      captain/
        reference/
        source/
        spritesheets/
        processed/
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
  characters/

scripts/
  core/
  systems/
  combat/
  crew/
  ship/
  narrative/
  ui/
  save/
  animation/
  debug/

docs/
  design/
  art/
  production/
  balancing/
  testing/
```

## Required Manager Responsibilities

### GameState

Tracks:
- Current act
- Current region
- Current voyage state
- Obsession value and tier
- Depth value and tier
- Ship state reference
- Crew roster reference
- Inventory
- Story flags
- Bosses defeated
- Save metadata

GameState should not contain all game logic. It should coordinate shared state.

### ShipManager

Tracks and modifies:
- Hull
- Mast
- Deck
- Harpoon platform
- Cannons
- Lower hold
- Fire
- Flooding
- Repairs
- Ship upgrades
- Ship speed modifiers

### CrewManager

Tracks and modifies:
- Crew roster
- Morale
- Loyalty
- Panic
- Injuries
- Death
- Crew roles
- Mutiny risk
- Crew assignments

### ObsessionManager

Tracks and modifies:
- Obsession value
- Obsession tier
- Combat bonuses
- Morale penalties
- Hallucination chance
- Mutiny modifiers
- Dialogue distortion flags
- Captain visual degradation hooks

### DepthManager

Tracks and modifies:
- Depth value
- Depth tier
- Weather intensity
- Region difficulty
- Enemy scaling
- Map distortion
- Hallucination scaling

## Data-Driven Content Rules

When adding enemies, bosses, crew, upgrades, regions, or animation specs:

1. Prefer adding a data file first.
2. Keep IDs stable and lowercase snake_case.
3. Do not hardcode one-off content into manager scripts unless unavoidable.
4. Keep gameplay tuning values in data or exported variables.
5. Document any new fields.

Example stable ID style:
- `captain`
- `captain_act_1`
- `captain_obsession_ahab`
- `blackfin_saint`
- `iron_tusk`
- `white_whale`
- `first_mate_harrow`
- `reinforced_oak_hull`
- `charted_waters`

## Naming Conventions

### Files

Use snake_case.

Good:
- `captain_idle.png`
- `captain_walk.png`
- `captain_attack_harpoon.png`
- `ship_manager.gd`
- `obsession_manager.gd`
- `blackfin_saint.tscn`

Bad:
- `CaptainFinalNEW.png`
- `ShipManagerFinal.gd`
- `new_script_2.gd`
- `BossThing.gd`

### Classes

Use PascalCase.

Examples:
- `ShipManager`
- `CrewMember`
- `ObsessionManager`
- `BossPhaseController`

### Signals

Use past-tense or event-style names.

Examples:
- `ship_section_damaged`
- `crew_member_died`
- `obsession_tier_changed`
- `depth_tier_changed`
- `boss_phase_changed`
- `captain_animation_changed`

## UI Rules

The UI should look like:
- Weathered ship logs
- Scratched brass
- Inked maps
- Blood-stained paper
- Ivory gauges
- Torn crew rosters

UI must remain readable even during horror effects.

Never let hallucination UI fully prevent the player from understanding critical survival information unless it is part of a specific scripted event.

## Pixel Art Rules

Use:
- Clear silhouettes
- Limited palette
- Strong contrast
- Region-specific color identity
- Readable attack telegraphs
- Low-resolution-friendly shapes
- Consistent sprite scale
- Consistent ground line across animation frames

Avoid:
- Excessive tiny detail that breaks at gameplay zoom
- Overly noisy sprites
- Blurry scaling
- Smooth high-res effects that clash with pixel art
- Inconsistent AI-generated frame proportions
- Baked checkerboard transparency

## Captain Asset Rules

Before importing captain art:

1. Verify real alpha transparency.
2. Remove any checkerboard background if baked into the PNG.
3. Normalize all frames to consistent dimensions.
4. Align boots to a consistent baseline.
5. Ensure pivot is bottom-center.
6. Ensure the harpoon is not clipped.
7. Create separate wider attack frames if needed.
8. Export at native pixel size.
9. Import with nearest-neighbor filtering.
10. Document frame count, FPS, loop mode, and hitbox timing.

## Combat Rules

### Sailing Combat

Must support:
- Heavy ship movement
- Wind and wave influence
- Harpoon aiming
- Cannon firing
- Collision hazards
- Damage management
- Crew assignment pressure

### Deck Combat

Must support:
- Captain movement
- Melee attacks
- Dodge
- Pistol or ranged option
- Repair interactions
- Crew panic
- Enemy boarding
- Environmental hazards
- Detailed captain sprite animation

### Underwater Combat

Must support eventually:
- Oxygen
- Pressure
- Limited visibility
- Slow movement
- Tether or harpoon movement
- Abyssal enemies
- Final boss mechanics

Do not implement underwater combat before sailing, deck, and harpoon combat are stable.

## Hallucination Rules

Hallucinations should be unsettling but not constantly frustrating.

Use sparingly:
- False silhouettes
- Fake UI flickers
- Audio whispers
- Phantom crew
- Misleading map blips
- Brief control pressure
- Captain visual flickers at high Obsession

Avoid:
- Constant fake damage spam
- Random unavoidable death
- Permanent unclear objectives
- Effects that make the game unreadable for long periods

## Testing Expectations

Every feature should include a basic way to test it.

Examples:
- Debug keys for increasing Obsession and Depth
- Debug panel for ship section damage
- Test enemy spawn
- Test morale drop
- Test save/load
- Test boss phase jump
- Test captain animation state changes
- Test sprite import and frame alignment

Do not remove useful debug tools until release prep. Gate them behind debug mode.

## Definition of Done

A task is done only when:

1. The requested feature works in-game.
2. Existing scenes still load.
3. No obvious errors appear in console.
4. The feature has basic UI or debug visibility.
5. Edge cases are handled.
6. Data files are valid.
7. Naming and organization match project conventions.
8. New assumptions are documented.
9. If art was added, transparency, scale, frame alignment, and import settings are verified.

## Codex Response Format

When completing a task, summarize:

1. What changed.
2. Files touched.
3. How to test.
4. Known limitations.
5. Suggested next step.

## Current Highest Priority

Build toward the vertical slice:

**New Bedford → Charted Waters → Blackfin Saint Hunt → Return to Port**

The captain should use the rugged detailed whaling-captain visual style in port and deck scenes as soon as practical.
