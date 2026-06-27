# Codex Phase Prompts — Leviathan: The White Abyss

Use these prompts one at a time. Do not paste all of them at once. Each prompt is intentionally scoped so Codex can make focused changes.

## How to Use These Prompts

Before each prompt:
1. Make sure the repo runs.
2. Commit or stash current work.
3. Paste one prompt into Codex.
4. Review changed files.
5. Run the project.
6. Fix errors before moving on.

After each prompt, ask Codex:
- What changed?
- Which files were touched?
- How do I test it?
- What is unfinished?

---

## Phase 0 — Project Audit

```text
Review this repo and identify the current engine/framework, folder structure, entry scenes, major scripts, art asset structure, and build/run commands.

Then compare the repo to the Leviathan: The White Abyss docs. Do not modify files yet. Give me:
1. Current architecture summary.
2. What already exists.
3. What is missing for the vertical slice.
4. Current art/sprite pipeline status.
5. Highest-risk files or systems.
6. Recommended next 5 implementation steps.
```

---

## Phase 1 — Project Foundation

```text
Set up the project foundation for Leviathan: The White Abyss.

Create or clean up the folder structure for assets, data, scenes, scripts, and docs. Add placeholder scenes for MainMenu, Port, Sailing, Deck, Underwater, and UI if they do not already exist.

Add a central GameState script/autoload appropriate for the current engine. It should track:
- current_act
- current_region
- voyage_state
- obsession_value
- obsession_tier
- depth_value
- depth_tier
- ship_state
- crew_roster
- inventory
- story_flags
- defeated_bosses
- captain_visual_variant

Keep the implementation minimal and safe. Do not build gameplay yet. Include comments and a short testing note.
```

---

## Phase 2 — Captain Art Folder and Metadata Setup

```text
Prepare the project for the detailed rugged captain sprite direction.

Create this folder structure if it does not exist:
assets/art/characters/captain/reference/
assets/art/characters/captain/source/
assets/art/characters/captain/spritesheets/
assets/art/characters/captain/processed/
assets/art/characters/captain/metadata/
data/animation/

Create a captain animation metadata file at:
data/animation/captain_animation_data.json

Use the intended detailed deck sprite profile:
- idle: 4 frames, 5 FPS, looping
- walk: 6 frames, 8 FPS, looping
- attack_harpoon: 6 frames, 10 FPS, not looping
- idle/walk frame target: 128x160 unless existing assets require another size
- attack frame target: 192x160 unless existing assets require another size

Do not create final art. Set up the structure and placeholder metadata cleanly.
```

---

## Phase 3 — Captain Sprite Processing

```text
Process the captain sprite sheets for game use.

Input source files are in:
assets/art/characters/captain/source/

Output cleaned files to:
assets/art/characters/captain/processed/

Requirements:
- Preserve the detailed rugged whaling captain style.
- Remove baked checkerboard backgrounds if present.
- Create real transparent PNGs.
- Split each sheet into equal frames.
- Normalize each frame to consistent dimensions.
- Align boots to the same baseline.
- Keep character scale consistent.
- Do not clip the harpoon.
- Reassemble clean horizontal sprite sheets.
- Update data/animation/captain_animation_data.json with final frame size, frame count, FPS, loop settings, pivot, and attack hit frames.
- Do not change unrelated files.
- Summarize any frames that still need manual art cleanup.
```

---

## Phase 4 — Captain Scene and Animation Controller

```text
Create or update the reusable Captain scene.

Requirements:
- Create scenes/characters/captain/captain.tscn or equivalent for the current engine.
- Add an animated sprite component.
- Add collision/hurtbox.
- Add attack hitbox disabled by default.
- Load or use captain animation metadata.
- Implement animation states:
  - idle
  - walk
  - attack_harpoon
  - hurt placeholder
  - death placeholder
- Attack hitbox should enable only on active attack frames.
- Add debug keys or debug UI to preview each animation.
- Use nearest-neighbor pixel-art import settings.
- Do not rewrite unrelated deck systems.

Summarize how to test the captain scene independently.
```

---

## Phase 5 — Sailing Controller

```text
Implement the first playable Sailing scene.

Requirements:
- Controllable 2D ship.
- Heavy nautical movement with acceleration, drag, turn rate, and max speed.
- Wind direction and wind influence.
- Wave push or current force.
- Basic collision with placeholder hazards.
- Camera follow.
- Simple HUD showing speed, wind direction, hull health, Obsession, and Depth.
- Tuning variables exposed in the editor or config.

Use placeholder art. Do not implement combat yet. Keep code modular and readable.
```

---

## Phase 6 — Ship Section Damage

```text
Add the modular ship damage system.

The ship must have these sections:
- hull
- mast
- deck
- harpoon_platform
- cannons
- lower_hold

Each section needs:
- max_health
- current_health
- damage_state
- critical_threshold
- repair_cost
- disabled/critical behavior hook

Add status effects:
- fire
- flooding

Add debug controls or a debug panel to damage and repair sections. Update the HUD to show section health and status effects.

Do not add complex visuals yet. Focus on clean working logic.
```

---

## Phase 7 — Deck Scene and Captain Controller

```text
Implement the Deck scene and connect the detailed Captain scene.

Requirements:
- Captain movement on ship deck.
- Idle/walk/attack animations using the detailed captain sprite.
- Harpoon melee attack.
- Dodge placeholder or basic dodge.
- Interact action.
- Repair interaction with damaged ship sections.
- Placeholder crew NPCs.
- Placeholder enemy that can damage the captain and ship.
- Basic deck HUD.

The player should be able to enter the Deck scene, move around, fight a simple enemy, and repair a ship section.

Make sure:
- Captain feet do not jitter across animation frames.
- Attack hitbox matches harpoon strike frames.
- The sprite does not blur.
- The harpoon is not clipped.
```

---

## Phase 8 — Crew Roster and Morale

```text
Implement the crew roster and morale system.

Create crew member data with:
- id
- name
- role
- health
- morale
- loyalty
- fear_resistance
- skill_level
- injury_state
- status

Roles:
- first_mate
- harpooner
- surgeon
- carpenter
- cook
- navigator
- gunner
- deckhand

Add overall crew morale calculation. Morale should decrease when:
- ship sections are damaged
- supplies are low
- Obsession is high
- Depth is high
- crew are injured or killed

Morale states:
- steady
- nervous
- afraid
- broken
- mutinous

Add UI or debug output for crew status. Keep it simple but expandable.
```

---

## Phase 9 — Obsession Meter

```text
Implement the Obsession system.

Obsession range: 0 to 100.

Tiers:
- Rational: 0–19
- Focused: 20–39
- Fevered: 40–59
- Possessed: 60–84
- Ahab: 85–100

Higher tiers should provide gameplay hooks:
- combat damage modifier
- harpoon cooldown modifier
- crew morale drain modifier
- hallucination chance
- mutiny risk modifier
- captain visual variant hook

Add debug controls to increase/decrease Obsession. Update HUD when tier changes. Add at least one simple hallucination event, such as a brief false whale silhouette or UI flicker.

Do not implement final Ahab art yet; just provide the hook.
```

---

## Phase 10 — Depth Meter

```text
Implement the Depth system.

Depth should have tiers:
- 0: Charted Waters
- 1: Cold Waters
- 2: Ísland Waters
- 3: Old Blood Waters
- 4: Dead Zone
- 5: White Abyss

Depth should affect:
- weather intensity
- encounter danger
- morale drain
- hallucination chance
- visual atmosphere

Add debug controls to change Depth tier. Update Sailing scene visuals using simple overlays, fog, or palette changes. Do not overbuild final art.
```

---

## Phase 11 — Harpoon System

```text
Implement ship-to-beast harpoon combat.

Requirements:
- Ship-mounted harpoon cannon.
- Aim direction.
- Fire harpoon.
- Harpoon projectile.
- Attach to valid beast target or weak point.
- Harpoon line visual.
- Line tension value.
- Damage over time or impact damage.
- Cut-line command.
- Cooldown.
- Basic weak-point detection.

Create a simple test sea beast with:
- health
- movement
- one weak point
- one attack
- retreat or death state

Add debug spawn for the test sea beast in Sailing scene.
```

---

## Phase 12 — Port Hub

```text
Implement the New Bedford port hub.

Create interactable locations:
- Tavern
- Shipyard
- Market
- Doctor
- Church
- Hunt Board

Minimum features:
- View crew
- Hire placeholder crew
- Repair ship
- Buy supplies
- Buy one ship upgrade
- Accept Blackfin Hunt
- Leave port for Sailing scene

If the port uses a visible player actor, use the detailed captain scene. Keep UI simple and readable. Connect all actions to GameState, inventory, ship, and crew systems.
```

---

## Phase 13 — Save and Load

```text
Implement save/load for the vertical slice.

Save:
- current act
- current region
- Obsession
- Depth
- ship section health
- ship status effects
- crew roster
- inventory
- story flags
- defeated bosses
- accepted hunt
- captain visual variant

Add:
- manual save at port
- autosave before boss
- autosave after boss
- continue from main menu

Use versioned save data. Include basic error handling for missing or old saves.
```

---

## Phase 14 — Blackfin Saint Boss

```text
Create the Blackfin Saint boss vertical slice.

Boss identity:
A diseased whale-like horror with a black fin, barnacled wounds, toxic blood/oil, and false saint-like visual motifs.

Phases:
1. Tracking phase
   - blood trails
   - dead fish patches
   - false lantern lure
2. Surface fight
   - tail slam
   - dive-and-ram
   - toxic spray
   - weak points
3. Deck breach
   - parasites board the ship
   - captain fights on deck
   - crew panic
   - final harpoon opportunity

Requirements:
- Boss health
- Phase state machine
- Clear telegraphs
- Ship damage
- Deck breach transition
- Captain animation remains functional during deck breach
- Obsession gain on victory
- Rewards on victory
- Return-to-port path after victory

Use placeholder boss art if necessary, but make the structure production-ready.
```

---

## Phase 15 — Vertical Slice Polish

```text
Polish the Blackfin Hunt vertical slice.

Focus only on:
- readability
- feedback
- basic effects
- sound hooks
- UI clarity
- bug fixes
- tuning
- scene transitions
- save/load reliability
- captain sprite alignment
- captain hitbox timing
- debug cleanup

Do not add new major content. Make the existing loop feel good:
New Bedford → Sailing → Tracking → Blackfin Saint → Deck breach → Victory → Return to Port.
```

---

## Phase 16 — QA Pass Prompt

```text
Perform a QA and architecture review of the current project.

Check:
- scene load errors
- broken references
- save/load issues
- missing data files
- unused or duplicate scripts
- UI readability
- ship damage edge cases
- Obsession and Depth tier transitions
- crew morale edge cases
- boss phase bugs
- debug tools
- captain sprite import settings
- captain animation baseline alignment
- captain attack hitbox timing
- performance risks

Do not make changes first. Report findings by severity:
P0: blocks game from running
P1: breaks vertical slice
P2: major quality issue
P3: polish or cleanup
Then propose the safest fix order.
```

---

## Phase 17 — Bug Fix Prompt Template

```text
Fix the following bug in the smallest safe way:

BUG:
[paste exact bug]

EXPECTED:
[paste expected behavior]

ACTUAL:
[paste actual behavior]

CONSTRAINTS:
- Do not rewrite unrelated systems.
- Preserve existing data IDs.
- Keep save compatibility if possible.
- Add a test path or explain how to test.
- Summarize files changed.
```

---

## Phase 18 — Feature Prompt Template

```text
Implement the following feature as a contained change:

FEATURE:
[paste feature]

DESIGN INTENT:
[paste why it exists and how it supports ship, crew, Obsession, Depth, or the rugged captain identity]

REQUIREMENTS:
- [requirement 1]
- [requirement 2]
- [requirement 3]

CONSTRAINTS:
- Keep it modular.
- Avoid unrelated rewrites.
- Use existing managers and signals where possible.
- Add debug visibility if it affects hidden state.
- Include how to test.

After implementation, summarize:
1. Files changed.
2. What works.
3. How to test.
4. Known limitations.
```
