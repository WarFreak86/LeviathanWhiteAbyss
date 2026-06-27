# Development Roadmap — Leviathan: The White Abyss

## Roadmap Philosophy

Build the smallest playable version of the full fantasy first.

The game should not begin production as a giant content project. It should begin as a tight loop:

**Port → Sailing → Hunt → Ship Damage → Deck Crisis → Victory/Failure → Return to Port**

The updated protagonist art direction should be integrated early because the captain is the player’s main emotional anchor.

## Milestone 0 — Documentation and Setup

Goal:
Prepare Codex and the repo for efficient work.

Deliverables:
- AGENTS.md
- README_LEVIATHAN.md
- Game design doc
- Technical architecture doc
- Vertical slice doc
- Data schemas
- Pixel art guide
- Captain art direction doc
- Sprite import and animation spec
- Art pipeline doc
- QA test plan
- Phase prompts

Exit criteria:
- Codex has stable instructions.
- Repo has a clear direction.
- Vertical slice scope is defined.
- Captain visual style is locked.

## Milestone 1 — Project Skeleton

Goal:
Create a clean playable project shell.

Deliverables:
- Main menu scene
- Port scene placeholder
- Sailing scene placeholder
- Deck scene placeholder
- Underwater scene placeholder
- GameState
- Basic scene transitions
- Debug mode flag
- Captain art folder structure

Exit criteria:
- Project runs.
- Player can move between placeholder scenes.
- GameState persists during runtime.
- Art folders are ready for captain sprite import.

## Milestone 2 — Captain Sprite Preparation

Goal:
Prepare the rugged captain sprite for use.

Deliverables:
- Captain reference file location
- Raw source sheet folder
- Processed sheet folder
- Animation metadata file
- Cleaned idle sheet
- Cleaned walk sheet
- Cleaned attack sheet
- Transparency verified
- Frame sizes normalized
- Ground line aligned

Exit criteria:
- Captain sheets are game-ready enough for prototype integration.
- Any manual cleanup needs are documented.

## Milestone 3 — Captain Scene and Controller

Goal:
Make the detailed captain playable.

Deliverables:
- Reusable captain scene
- Animated sprite component
- Idle/walk/attack animations
- Collision shape
- Hurtbox
- Attack hitbox
- Animation state controller
- Debug animation preview

Exit criteria:
- Captain can idle, walk, and attack in an isolated test scene.
- Attack hitbox matches the harpoon strike.

## Milestone 4 — Sailing Prototype

Goal:
Make ship movement feel good.

Deliverables:
- Ship controller
- Acceleration
- Drag
- Turning weight
- Wind influence
- Wave/current influence
- Collision
- Camera follow
- Basic sailing HUD

Exit criteria:
- Ship feels heavy but controllable.
- Sailing is understandable without combat.

## Milestone 5 — Ship Damage Prototype

Goal:
Make the ship vulnerable and modular.

Deliverables:
- Ship sections:
  - hull
  - mast
  - deck
  - harpoon_platform
  - cannons
  - lower_hold
- Damage states
- Repair logic
- Fire status
- Flooding status
- Debug damage controls
- Ship damage UI

Exit criteria:
- Player can damage and repair ship sections.
- Damage affects gameplay hooks.
- Ship state can be saved later.

## Milestone 6 — Deck Prototype

Goal:
Make the captain playable on the ship deck.

Deliverables:
- Deck layout
- Detailed captain scene integrated
- Captain movement
- Harpoon attack
- Dodge placeholder
- Repair interaction
- Placeholder enemy
- Placeholder crew
- Deck HUD

Exit criteria:
- Player can fight and repair on deck.
- Captain looks and moves in the intended style.
- Deck scene supports crisis gameplay.

## Milestone 7 — Harpoon Combat Prototype

Goal:
Create the first ship-to-beast combat loop.

Deliverables:
- Harpoon cannon
- Aim
- Fire
- Projectile
- Attachment
- Harpoon line
- Line tension
- Cut line
- Test beast
- Weak point
- Damage

Exit criteria:
- Player can fight a test beast from the ship.
- Harpoon line decisions matter.

## Milestone 8 — Crew and Morale

Goal:
Make crew affect survival.

Deliverables:
- Crew roster
- Roles
- Morale value
- Morale states
- Loyalty
- Injury/death
- Panic hooks
- Crew UI
- Debug morale controls

Exit criteria:
- Crew morale changes from gameplay events.
- Low morale has visible consequences.

## Milestone 9 — Obsession System

Goal:
Make the captain’s obsession mechanically meaningful.

Deliverables:
- Obsession value
- Obsession tiers
- Combat buff hooks
- Morale penalty hooks
- Hallucination chance
- Mutiny risk hook
- Captain visual variant hook
- HUD effects
- Debug controls

Exit criteria:
- Obsession feels useful and dangerous.
- Tier changes are clear.
- Future captain visual degradation is supported.

## Milestone 10 — Depth System

Goal:
Make deeper waters alter the world.

Deliverables:
- Depth tiers
- Weather intensity modifiers
- Encounter danger modifiers
- Morale drain modifiers
- Visual atmosphere modifiers
- Hallucination frequency modifier
- Debug controls

Exit criteria:
- Sailing at higher Depth feels different.
- Depth clearly escalates danger.

## Milestone 11 — Port Hub

Goal:
Complete the preparation loop.

Deliverables:
- New Bedford hub
- Tavern
- Shipyard
- Market
- Doctor
- Church
- Hunt board
- Crew hiring
- Repairs
- Supplies
- One upgrade
- Leave port flow
- Optional visible captain actor

Exit criteria:
- Player can prepare for a hunt.
- Port actions affect gameplay state.

## Milestone 12 — Save/Load

Goal:
Persist vertical slice state.

Deliverables:
- Save file format
- Manual save at port
- Autosave before boss
- Autosave after boss
- Continue flow
- Error handling
- Versioning
- Captain visual variant saved

Exit criteria:
- Player can stop and resume.
- Major state persists correctly.

## Milestone 13 — Blackfin Hunt Vertical Slice

Goal:
Create the first complete playable loop.

Deliverables:
- Blackfin Saint hunt quest
- Tracking sequence
- False lantern lure
- Boss Phase 1
- Boss Phase 2
- Deck breach
- Parasites
- Captain deck combat during breach
- Final harpoon
- Rewards
- Obsession increase
- Return to port

Exit criteria:
- Player can complete the Blackfin Hunt.
- Loop feels like the intended game.
- Captain art supports the tone.

## Milestone 14 — Vertical Slice Polish

Goal:
Make the slice presentable.

Deliverables:
- Improved feedback
- Basic effects
- Placeholder sound hooks
- UI readability pass
- Boss tuning
- Movement tuning
- Captain animation polish
- Hitbox tuning
- Save/load hardening
- Bug fixes
- Basic accessibility options

Exit criteria:
- Slice can be shown to others.
- Core fantasy is clear.

## Milestone 15 — Act I Expansion

Goal:
Expand early game content.

Deliverables:
- Prologue
- Ship rebuilding sequence
- Additional lesser hunts
- Additional upgrades
- More crew dialogue
- Act I ending clue
- Early hallucination events
- Optional Act I captain variant polish

Exit criteria:
- Act I feels like a coherent chapter.

## Milestone 16 — Act II Expansion

Goal:
Build frozen uncharted waters.

Deliverables:
- Ísland region
- Ice navigation
- Islander faction
- Iron Tusk boss
- Megalodon boss
- Glacial hazards
- New upgrades
- Act II story scenes
- More worn captain variant

Exit criteria:
- Game escalates from maritime survival to mythic horror.

## Milestone 17 — Act III Expansion

Goal:
Build madness and mutiny.

Deliverables:
- Dead Zone
- Severe hallucinations
- Mutiny system
- First Mate boss
- Aqua Dementia event
- Crew collapse
- Final route reveal
- Possessed captain variant

Exit criteria:
- The ship turns inward.
- The captain feels dangerous to his own crew.

## Milestone 18 — Act IV Expansion

Goal:
Build final abyss encounter.

Deliverables:
- White Abyss region
- White Whale surface fight
- Ship destruction sequence
- Diving suit gameplay
- Underwater final battle
- Trench climax
- Epilogue
- Ahab captain variant
- Diving suit captain variant

Exit criteria:
- Final act pays off the entire game fantasy.

## Milestone 19 — Full Game Polish

Goal:
Prepare for demo or release.

Deliverables:
- Art polish
- Audio polish
- Performance pass
- Controller support
- Accessibility
- Balancing
- Bug fixing
- Save stability
- Steam page assets
- Trailer capture
- Press kit

Exit criteria:
- Game is ready for public demo, playtest, or launch.

## Current Recommended Next Step

If no project exists yet:

Start with Milestone 1.

If a project already exists:

Run the Phase 0 Project Audit prompt first.

If the project already has basic movement:

Start with Captain Sprite Preparation and Captain Scene integration.
