# Vertical Slice Plan — The Blackfin Hunt

## Purpose

The vertical slice proves the core identity of Leviathan: The White Abyss before full production begins.

It should answer:

1. Is sailing tense?
2. Is the ship worth protecting?
3. Does the crew matter?
4. Is Obsession tempting?
5. Does Depth create dread?
6. Is sea monster combat fun?
7. Does returning to port feel rewarding?
8. Does the rugged captain visually fit the world?

## Vertical Slice Name

**The Blackfin Hunt**

## Player Experience Summary

The captain returns to New Bedford after surviving the destruction of his former ship. He hires a small crew, repairs a damaged vessel, accepts a hunt for a diseased whale-like horror called the Blackfin Saint, sails into charted but dangerous waters, tracks blood and false lanterns, fights the creature, survives a deck breach, returns to port with resources, and experiences the first serious rise of Obsession.

## Required Playable Content

### 1. Main Menu

Minimum:
- New Game
- Continue
- Options
- Quit

Style:
- Dark ocean background
- Pale whale silhouette
- Ship bell or low whale call
- Pixel font with readable fallback

### 2. Intro Scene

Minimum:
- Text or simple playable aftermath
- Establish old ship destroyed
- Captain scarred
- White Whale introduced as impossible threat

Do not overbuild cinematic systems early. Text cards and limited pixel animation are acceptable.

### 3. Captain Integration

Minimum:
- Detailed captain appears in deck scene.
- Captain has idle animation.
- Captain has walk animation.
- Captain has harpoon attack animation.
- Attack hitbox is tied to correct frames.
- Captain ground line does not jitter.
- Sprite has real transparency.
- Godot import uses nearest-neighbor filtering.

The captain should match the rugged whaling captain direction:
- Gray beard.
- Knit cap.
- Worn blue coat.
- Tan shearling collar.
- Heavy boots.
- Long harpoon.

### 4. New Bedford Port

Interactable locations:
- Tavern
- Shipyard
- Market
- Doctor
- Church
- Hunt Board

Minimum functions:
- Hire crew
- Repair ship
- Buy supplies
- Accept Blackfin Hunt
- Leave port

The captain sprite can be shown in port scenes if the port uses character actors.

### 5. Crew Roster

Minimum crew:
- First Mate
- Harpooner
- Carpenter
- Surgeon
- 2 Deckhands

Each should have:
- Name
- Role
- Health
- Morale
- Loyalty
- Status

### 6. Sailing Region

Region:
- Charted Waters

Features:
- Ship movement
- Wind
- Waves
- Basic hazards
- Fog pockets
- Floating wreckage
- Blood trail markers
- False lantern lure event

### 7. Ship System

Minimum sections:
- Hull
- Mast
- Deck
- Harpoon Platform
- Lower Hold

Minimum statuses:
- Fire
- Flooding

### 8. Obsession System

Minimum:
- Value 0–100
- Tier display
- Increase after violent or reckless actions
- Combat bonus at higher tier
- Morale penalty at higher tier
- At least one hallucination trigger

Optional for slice:
- Slight visual flicker or alternate idle at high Obsession

### 9. Depth System

Minimum:
- Tier 0 and Tier 1
- Depth increases during hunt
- Visual atmosphere changes slightly
- Enemy danger modifier

### 10. Blackfin Saint Boss

Boss identity:
- Diseased whale-like horror
- Barnacled body
- Black fin
- False sanctified imagery
- Toxic blood/oil

Boss phases:
1. Tracking
2. Surface fight
3. Deck breach

### 11. Return to Port

After victory:
- Gain resources
- Gain Obsession
- Crew morale changes
- Ship damage persists until repaired
- Unlock one upgrade
- Trigger First Mate warning dialogue

## Blackfin Saint Detailed Design

### Phase 1: Tracking

Goal:
- Teach hunt preparation and monster tracking.

Events:
- Blood trails in water
- Dead fish patches
- False lantern lights
- Crew comments
- Compass twitch near target

Player actions:
- Follow trail
- Avoid rocks
- Manage fog
- Decide whether to inspect wreckage

Potential hazard:
- Lantern Lure ambush

### Phase 2: Surface Fight

Goal:
- Teach harpoon combat.

Boss attacks:
- Tail slam
- Side breach
- Toxic blowhole spray
- Dive-and-ram
- Summon small parasites

Player actions:
- Aim harpoon at weak spots
- Maneuver ship
- Avoid rams
- Repair hull
- Fire cannon if available
- Cut harpoon line if dragged

Weak points:
- Barnacle-free wound
- Eye
- Torn fin
- Exposed ribs

### Phase 3: Deck Breach

Goal:
- Teach deck combat under ship pressure.

Trigger:
- Boss slams against ship and parasite creatures board.

Events:
- Deck takes damage
- Parasites climb aboard
- Crew panics
- Captain must fight directly
- Carpenter can repair while protected

Player actions:
- Kill parasites
- Repair deck/hull
- Rally crew
- Return to harpoon platform
- Fire final harpoon

The detailed captain sprite should be especially visible here.

## Required Systems for Slice

### Sailing Controller

Must include:
- Acceleration
- Turning
- Drag
- Wind influence
- Wave push
- Collision
- Tunable variables

### Ship Damage

Must include:
- Damage per section
- Critical thresholds
- Repair interaction
- UI display
- Fire/flooding hooks

### Captain Controller

Must include:
- Movement
- Harpoon melee attack
- Dodge or placeholder dodge
- Interact
- Repair action
- Animation state changes
- Attack hitbox timing

### Captain Sprite Import

Must include:
- Idle sheet
- Walk sheet
- Attack sheet
- Animation metadata
- Nearest-neighbor import
- Frame alignment
- Pivot/origin setup
- Hurtbox
- Attack hitbox

### Harpoon System

Must include:
- Aim
- Fire
- Attach
- Line tension
- Damage
- Cut line
- Weak-point hit detection

### Crew Morale

Must include:
- Overall morale value
- Role list
- Morale changes from damage
- Panic chance
- Basic crew status UI

### Obsession

Must include:
- Gain/loss
- Tier display
- Combat modifier hook
- Hallucination hook

### Depth

Must include:
- Tier display
- Atmosphere modifier
- Encounter danger modifier

### Port Hub

Must include:
- Repair
- Hire
- Buy
- Upgrade
- Hunt select

### Save/Load

Minimum:
- Save at port
- Autosave before boss
- Autosave after boss

## Vertical Slice Acceptance Checklist

### Gameplay

- [ ] Player can start new game.
- [ ] Player can enter New Bedford.
- [ ] Captain appears in correct visual style.
- [ ] Captain idle animation works.
- [ ] Captain walk animation works.
- [ ] Captain harpoon attack animation works.
- [ ] Attack hitbox matches active frames.
- [ ] Player can hire or view crew.
- [ ] Player can repair ship.
- [ ] Player can buy supplies.
- [ ] Player can accept Blackfin Hunt.
- [ ] Player can sail the ship.
- [ ] Ship movement feels heavy but controllable.
- [ ] Player can follow tracking clues.
- [ ] Blackfin Saint encounter starts correctly.
- [ ] Player can damage boss with harpoon.
- [ ] Boss damages ship sections.
- [ ] Player can repair during or after combat.
- [ ] Deck breach occurs.
- [ ] Player can fight parasites on deck.
- [ ] Boss can be defeated.
- [ ] Rewards are granted.
- [ ] Obsession increases.
- [ ] Crew morale changes.
- [ ] Player can return to port.
- [ ] Game can save and load.

### Mood

- [ ] Ocean feels dangerous.
- [ ] Boss feels larger than the ship.
- [ ] Crew dialogue reinforces fear.
- [ ] Obsession feels tempting.
- [ ] Captain feels like a grim whaling survivor.
- [ ] Art direction reads as grim maritime horror.
- [ ] Audio supports dread.

### Technical

- [ ] No major console errors.
- [ ] Scenes load reliably.
- [ ] Save/load does not corrupt state.
- [ ] Debug tools exist for key meters.
- [ ] Data files are valid.
- [ ] Code is modular enough for expansion.
- [ ] Captain sprites have real transparency.
- [ ] Captain sprite sheets use consistent frame dimensions.
- [ ] Captain frame baseline does not jitter.
- [ ] Pixel-art import settings are correct.

## Out of Scope for Vertical Slice

Do not implement yet:
- Full Act II
- Ísland region
- Iron Tusk
- Megalodon
- Full mutiny system
- White Whale final boss
- Underwater final combat
- Full ending system
- Large crew personal quest system
- Complete economy balancing
- Final art polish for all characters
- Full controller support

## Slice Success Standard

The slice is successful when a player can complete a 20–40 minute loop and understand the game’s identity without reading design docs.

The captain should visually communicate the game’s tone immediately.
