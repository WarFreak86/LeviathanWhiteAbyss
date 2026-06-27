# Leviathan: The White Abyss — Project README

## Overview

**Leviathan: The White Abyss** is a 2D pixel-art seafaring survival-horror action-RPG about a disgraced whaling captain who becomes consumed by revenge against an impossible pale leviathan.

The player manages a ship, crew, supplies, morale, sanity, and escalating supernatural pressure while sailing deeper into uncharted waters.

## Current Protagonist Art Direction

The playable captain should look like a rugged older whaling captain / harpooner:

- Thick gray beard and mustache.
- Weathered scarred face.
- Dark knit cap.
- Long worn navy-blue coat.
- Tan shearling/fur collar.
- Dark ribbed sweater.
- Brown belt and utility pouch.
- Muddy trousers.
- Heavy dark boots.
- Long whaling harpoon.

This is now the intended protagonist visual direction. The game should not use a cute/chibi captain or a clean pirate fantasy hero. The captain should look cold, exhausted, dangerous, and believable on a storm-battered 19th-century whaling deck.

## Genre

Seafaring Survival-Horror / Action-RPG

Comparable mood references:
- Bloodborne: oppressive gothic horror, obsession, brutality
- Sea of Thieves: ship fantasy and naval adventure foundation
- Return of the Obra Dinn: maritime dread, death, investigation, old-world presentation
- Lovecraftian horror: reality distortion and unknowable sea gods

## Core Game Promise

Leave port with a damaged ship and desperate crew. Sail into violent seas. Hunt sea monsters. Return with blood, oil, bone, and trauma. Upgrade the ship. Push deeper. Become stronger through Obsession while losing your crew, humanity, and grip on reality.

## Core Features

- 2D pixel-art ocean exploration
- Heavy ship movement and survival systems
- Modular ship damage
- Crew morale and loyalty
- Obsession meter that grants power at a cost
- Depth meter that warps world, navigation, enemies, and sanity
- Harpoon-based sea monster combat
- Detailed deck-combat captain sprite
- Deck combat against boarders, beasts, and mutineers
- Port hub upgrades, recruitment, and supplies
- Multi-phase leviathan boss fights
- Narrative descent from revenge to madness
- Final underwater abyss sequence

## Main Story Acts

### Act I: The Call to the Sea

The captain survives the destruction of his former ship by a pale leviathan. He returns to port disgraced and scarred, rebuilds with a ragged crew, and hunts lesser horrors in charted waters.

### Act II: Beyond the Charts

The ship leaves civilization and enters frozen, uncharted seas. The crew faces brutal islanders, glacial labyrinths, armored walrus horrors, and prehistoric predators.

### Act III: Descent into Madness

The captain’s Obsession peaks. Crew morale collapses. Mutiny erupts. The ship drifts into the Dead Zone, where hallucinations and clairvoyant visions reveal the abyssal route to the White Whale.

### Act IV: The Abyss

The White Whale surfaces. The ship is destroyed during a massive final encounter. The captain descends beneath the waves in a diving suit and kills the beast in the trench, dying with it.

## Primary Systems

### Ship System

The ship has modular sections:
- Hull
- Mast
- Deck
- Harpoon platform
- Cannons
- Lower hold

Each can be damaged, repaired, disabled, or affected by fire/flooding.

### Crew System

Crew members have:
- Role
- Health
- Morale
- Loyalty
- Fear resistance
- Skill level
- Injury state
- Personal event hooks

Crew roles include:
- First Mate
- Harpooner
- Surgeon
- Carpenter
- Cook
- Navigator
- Gunner
- Deckhand

### Obsession System

Obsession is the captain’s fixation. Higher Obsession gives combat power but causes crew collapse, hallucinations, mutiny, and darker story paths.

Tiers:
1. Rational
2. Focused
3. Fevered
4. Possessed
5. Ahab

Obsession should eventually affect the captain visually:
- More damaged coat
- Darker posture
- Blood/salt stains
- More frantic idle animation
- Whale-bone charms or ritual details
- Final Ahab-state variant

### Depth System

Depth is how far the ship has sailed beyond reality.

Tiers:
0. Charted Waters
1. Cold Waters
2. Ísland Waters
3. Old Blood Waters
4. Dead Zone
5. White Abyss

## First Vertical Slice

Build this first:

**The Blackfin Hunt**

Included:
- Main menu
- New Bedford port hub
- One ocean sailing region
- Ship movement
- Ship damage
- Basic crew morale
- Basic Obsession and Depth
- Harpoon combat
- Blackfin Saint boss
- Return-to-port rewards
- Save/load
- Integrated detailed captain idle/walk/attack animations for deck and port use

## Development Rule

Do not build the whole game first. Build the vertical slice first, polish the core loop, then expand act by act.
