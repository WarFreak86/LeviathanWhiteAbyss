# Game Design Document — Leviathan: The White Abyss

## 1. Design Summary

Leviathan: The White Abyss is a 2D pixel-art survival-horror action-RPG where the player commands a whaling vessel across increasingly unnatural seas. The experience is built around ship survival, crew management, monster hunting, and the captain’s psychological collapse.

The game is not about becoming a clean heroic adventurer. It is about making increasingly terrible decisions in pursuit of a godlike monster.

## 2. Player Role

The player is the captain.

Responsibilities:
- Navigate dangerous waters
- Choose hunts
- Manage supplies
- Protect or exploit crew
- Upgrade ship
- Fight sea monsters
- Make moral decisions
- Decide when to retreat
- Decide how much Obsession to embrace

## 3. Protagonist Identity

The captain should be visually and mechanically grounded.

He is:
- Older.
- Scarred.
- Weathered.
- Physically heavy and deliberate.
- Experienced at sea.
- Believable as both captain and harpooner.
- Slowly becoming monstrous through Obsession.

His appearance:
- Dark knit cap.
- Gray beard.
- Scarred face.
- Long worn blue coat.
- Tan shearling collar.
- Dark sweater.
- Belt pouch.
- Heavy boots.
- Long whaling harpoon.

This visual design supports the story arc: a working whaling captain becoming a mythic Ahab figure.

## 4. Core Loop

### Strategic Loop

1. Port preparation
2. Crew management
3. Ship repair
4. Supply purchase
5. Hunt selection
6. Voyage launch

### Voyage Loop

1. Navigate region
2. Manage weather and hazards
3. Respond to crew events
4. Track monster
5. Decide whether to continue or retreat
6. Enter combat

### Combat Loop

1. Read monster telegraph
2. Maneuver ship
3. Assign crew
4. Fire harpoon/cannon
5. Repair damage
6. Board/deck combat if breached
7. Survive phase transition
8. Finish or flee

### Consequence Loop

1. Gain resources
2. Gain Obsession
3. Increase Depth
4. Lose or traumatize crew
5. Unlock upgrades
6. Trigger story events

## 5. Main Game Modes

### 5.1 Sailing Mode

Camera:
- Top-down or angled 2D
- Ship centered with readable water around it

Primary interactions:
- Steer ship
- Manage sails
- Aim harpoon
- Fire weapons
- Avoid hazards
- Read compass/map
- Assign crew to repairs/weapons
- Navigate weather

Core challenge:
- Heavy ship handling under pressure

### 5.2 Deck Mode

Camera:
- Side-view or 3/4 side-view deck layout

Primary interactions:
- Move captain
- Fight enemies
- Repair ship sections
- Rescue crew
- Cut tentacles/lines
- Use pistol/harpoon
- Command crew
- Interact with ship stations

Core challenge:
- Close-quarters survival while the ship collapses around you

Deck mode should use the detailed captain sprite. This is where the player should feel the captain’s physical weight and grim personality most strongly.

### 5.3 Port Mode

Camera:
- Static or side-scrolling hub scenes

Primary interactions:
- Repair ship
- Buy supplies
- Hire crew
- Upgrade parts
- Read rumors
- Trigger crew events
- Accept hunts
- Reduce morale damage
- Attempt to reduce Obsession

Core challenge:
- Preparation and consequence management

Port mode should also use the detailed captain sprite, especially in tavern, shipyard, church, and dialogue scenes.

### 5.4 Underwater Mode

Camera:
- Side-view claustrophobic exploration/combat

Primary interactions:
- Move slowly in diving suit
- Manage oxygen
- Manage pressure
- Use lantern
- Fire tether/harpoon
- Cut free
- Attack weak points
- Survive abyssal threats

Core challenge:
- Isolation and pressure under time constraints

## 6. Obsession Meter

### Purpose

Obsession is the central temptation mechanic. It rewards aggression and pursuit while damaging crew trust and reality perception.

### Value Range

Recommended:
- 0 to 100

### Tiers

#### Rational: 0–19

Effects:
- No major buffs
- Stable UI
- Normal crew behavior
- Captain sprite appears mostly intact and controlled

#### Focused: 20–39

Benefits:
- Minor harpoon aim stability
- Slight bonus against tracked beasts

Costs:
- Occasional crew concern dialogue
- Slightly darker idle posture

#### Fevered: 40–59

Benefits:
- Faster attack recovery
- Improved weak-point hints
- Blood trail visibility

Costs:
- Minor hallucinations
- Faster morale drain
- Captain idle can show hand tremor or staring behavior

#### Possessed: 60–84

Benefits:
- Strong melee damage
- Harpoon cooldown reduction
- Fear resistance

Costs:
- Crew refusal chance
- False UI events
- Increased monster ambush chance
- Mutiny risk starts
- Captain sprite should look more worn, bloodied, and aggressive where art budget allows

#### Ahab: 85–100

Benefits:
- Extreme boss damage windows
- Final harpoon abilities
- Can ignore some stagger
- Hidden abyssal weak points visible

Costs:
- Severe morale drain
- Mutiny likely
- Dialogue distortion
- Hallucinations become dangerous
- Dark ending flags
- Final captain variant should feel almost ghostlike or monstrous

### Obsession Gain Events

- Killing sea beasts
- Pursuing White Whale trail
- Ignoring crew safety
- Staying at sea too long
- Using cursed upgrades
- Reading forbidden logs
- Winning while ship is critically damaged
- Killing mutineers
- Refusing to retreat

### Obsession Reduction Events

- Resting in port
- Funeral rites
- Sparing crew
- Abandoning a hunt
- Burning cursed relics
- Accepting First Mate counsel
- Feeding and paying crew
- Returning before disaster

Reduction should be possible but limited.

## 7. Depth Meter

### Purpose

Depth is progression into hostile unreality. It affects the world outside the captain.

### Value Range

Recommended:
- 0 to 5 tier system
- Optional internal 0–100 progress value

### Tiers

#### 0: Charted Waters

- Natural weather
- Basic sea beasts
- Reliable compass
- Safe port access

#### 1: Cold Waters

- Fog
- Ice hazards
- Stronger monsters
- Morale pressure

#### 2: Ísland Waters

- Glacial maze
- Hostile islanders
- Ritual encounters
- Navigation tension

#### 3: Old Blood Waters

- Prehistoric predators
- Blood scent mechanics
- Larger bosses
- Aggressive ambushes

#### 4: Dead Zone

- No wind
- Boiling water
- Severe hallucinations
- Crew madness
- Mutiny triggers

#### 5: White Abyss

- Final region
- No safe return
- Reality collapse
- White Whale encounter

## 8. Crew System

### Crew Member Attributes

Each crew member should have:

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

### Roles

#### First Mate

- Stabilizes morale
- Advises against reckless choices
- Can lead mutiny
- Major Act III narrative role

#### Harpooner

- Improves harpoon damage
- Helps reveal monster weak points
- Useful in boss hunts

#### Surgeon

- Treats injuries
- Reduces infection
- Improves survival after disasters

#### Carpenter

- Repairs ship sections faster
- Reduces wood/repair costs

#### Cook

- Improves food efficiency
- Morale recovery
- Risky late-game food choices

#### Navigator

- Reduces map distortion
- Detects storms
- Improves route planning

#### Gunner

- Improves cannon reload and accuracy

#### Deckhands

- General repair, reload, and emergency labor

### Morale States

#### Steady

Crew obeys normally.

#### Nervous

Minor delay in orders.

#### Afraid

Chance to hesitate or fail tasks.

#### Broken

Crew may freeze, flee, or abandon stations.

#### Mutinous

Crew may refuse orders, sabotage, or attack.

## 9. Ship System

### Ship Sections

Each section should have:
- `id`
- `display_name`
- `max_health`
- `current_health`
- `damage_state`
- `critical_threshold`
- `repair_cost`
- `active_status_effects`

### Sections

#### Hull

Main survival section. If destroyed, ship sinks.

#### Mast

Controls movement and escape.

#### Deck

Controls captain movement and deck combat safety.

#### Harpoon Platform

Controls beast-hunting capability.

#### Cannons

Controls broadside defense and naval combat.

#### Lower Hold

Controls supplies. Damage can destroy resources and cause flooding.

### Ship Status Effects

- Fire
- Flooding
- Ice buildup
- Hull rot
- Curse growth
- Broken rudder
- Torn sails
- Infestation

## 10. Combat

### Sailing Combat Objectives

- Position ship correctly
- Read monster movement
- Use harpoons and cannons
- Avoid rocks, ice, waves, and ramming attacks
- Keep crew alive
- Repair under pressure

### Deck Combat Objectives

- Protect captain
- Fight boarders/mutineers/parasites
- Repair critical damage
- Rescue crew
- Cut lines or tentacles
- Reach objective stations

### Captain Combat Feel

The captain should feel heavy, experienced, and brutal.

Attack animation should include:
- Clear wind-up
- Forceful harpoon thrust or chop
- Strong follow-through
- Recovery window
- Hitbox active frames documented
- Harpoon not clipping outside frame

### Boss Combat Structure

Most major sea bosses should include:
1. Tracking phase
2. First contact
3. Harpoon/cannon phase
4. Ship damage escalation
5. Deck breach or special phase
6. Final risk/reward damage window
7. Consequence scene

## 11. Boss Design

### Blackfin Saint

Early vertical slice boss.

Themes:
- Disease
- False sanctity
- Polluted whale
- Barnacled horror

Phases:
1. Blood trail tracking
2. Surface harpoon combat
3. Parasite deck breach

### Iron Tusk

Act II armored walrus horror.

Themes:
- Ice
- Armor
- Brutality
- Glacial survival

Phases:
1. Ice tracking
2. Charge attacks
3. Armor breaking
4. Deck breach
5. Final drag through ice

### Megalodon

Act II prehistoric predator.

Themes:
- Ancient hunger
- Blood in water
- Apex terror

Phases:
1. Blood trail
2. Shadow attacks
3. Broadside chase
4. Bite-hold deck phase
5. Frenzy

### First Mate

Act III human boss.

Themes:
- Betrayal
- Moral reckoning
- Captain’s corruption

Phases:
1. Crew confrontation
2. Duel
3. Crew command interference
4. Storm deck climax

### White Whale

Final boss.

Themes:
- God-beast
- Revenge
- Ship death
- Abyssal sacrifice

Phases:
1. Surface marking
2. Storm fight
3. Ship destruction
4. Underwater descent
5. Trench kill

## 12. Win/Loss Conditions

### Voyage Failure

Possible failure states:
- Ship sinks
- Captain dies
- Crew fully mutinies
- Supplies collapse in deep waters
- Boss drags ship under

### Campaign Endings

Possible ending variants:
- Total sacrifice: captain and crew lost, whale dead
- Lone survivor: one crew member lives with the story
- Dark obsession ending: captain becomes myth/monster
- Mercy ending: possible only if Obsession is controlled, but should still be tragic

## 13. Design Priority

Build systems in this order:

1. Sailing movement
2. Ship damage
3. Deck movement/combat
4. Detailed captain sprite import
5. Harpoon combat
6. Basic enemy
7. Crew morale
8. Obsession
9. Depth
10. Port loop
11. First boss
12. Save/load
13. Full vertical slice
