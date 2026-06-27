# Pixel Art Style Guide — Leviathan: The White Abyss

## 1. Visual Goal

The game should look like a grim 19th-century maritime nightmare rendered in readable, atmospheric pixel art.

The world should feel:
- Wet
- Cold
- Rotten
- Violent
- Salt-stained
- Gothic
- Haunted
- Ancient beneath the surface

The ocean is not a backdrop. It is an enemy.

## 2. Updated Character Style

The protagonist now uses a more detailed pixel-art style.

The captain should resemble a rugged older whaling captain:
- Gray beard.
- Scarred weathered face.
- Dark knit cap.
- Long worn blue coat.
- Tan shearling collar.
- Dark sweater.
- Belt pouch.
- Heavy boots.
- Long harpoon.

This pushes the character art direction closer to detailed cinematic pixel art rather than tiny retro sprites.

Recommended influence category:
- Detailed survival-horror pixel art.
- Gritty maritime character sprites.
- Readable high-detail 2D action sprites.

Avoid:
- Chibi scale.
- Generic pirate clichés.
- Clean heroic fantasy.
- Overly bright cartoon colors.

## 3. Core Visual Principles

### Readability First

Even with heavy atmosphere, the player must be able to read:
- Ship direction
- Hazards
- Boss attacks
- Weak points
- Crew locations
- Fire/flooding
- Interactable stations
- Critical UI warnings
- Captain attack states

### Strong Silhouettes

Important shapes should be recognizable at a glance:
- Captain
- First Mate
- Harpooner
- Ship
- White Whale
- Boss weak points
- Rocks
- Icebergs
- Tentacles
- Harpoon lines

### Beautifully Ugly

Avoid clean fantasy prettiness. Use:
- Broken wood
- Rust
- Tar
- Whale blood
- Bruised skies
- Dirty cloth
- Pale flesh
- Sickly lantern glow
- Heavy shadows

## 4. Resolution and Scale

Recommended internal resolution:
- 426×240 minimum for detailed sprite readability
- 480×270 or 640×360 if the detailed sprite needs more breathing room
- Scale up using nearest-neighbor

Tile size:
- 16×16 or 32×32 depending on environment detail

Captain sprite:
- 96×128 or 128×160 for idle/walk
- Wider frames for harpoon attacks

Crew sprites:
- Slightly smaller than captain where appropriate
- 80–90% of captain visual scale

Large bosses:
- Segmented and often larger than screen

UI:
- Must remain readable at target resolution.
- Avoid tiny text.
- Use pixel font with readability fallback.

## 5. Color Palette Direction

### Global Palette Identity

Use muted, dirty tones.

Core recurring colors:
- Tar black
- Cold gray
- Wet brown
- Rust red
- Whale bone ivory
- Pale corpse white
- Lantern amber
- Deep ocean blue-black
- Bruised purple
- Sickly green

Avoid:
- Bright cartoon blues
- Clean pirate gold
- Saturated tropical colors
- Smooth neon except rare horror accents

## 6. Region Palettes

### Charted Waters

Mood:
- Dangerous but still natural

Colors:
- Cold gray
- Muted navy
- Wet brown
- Rope tan
- Lantern amber
- Rust red

### Storm Belt

Mood:
- Violent weather

Colors:
- Black navy
- Electric white
- Slate blue
- Dark teal
- Thunder purple

### Ísland / Glacial Maze

Mood:
- Frozen, brutal, ritualistic

Colors:
- Ice blue
- Bone white
- Frozen gray
- Charcoal
- Ritual red

### Old Blood Sea

Mood:
- Prehistoric predator territory

Colors:
- Black water
- Deep crimson
- Shark gray
- Ancient bone
- Rotten yellow

### Dead Zone

Mood:
- Stagnant madness

Colors:
- Bruised purple
- Dead green
- Pale gray
- Black
- Sick yellow

### White Abyss

Mood:
- Cosmic finality

Colors:
- Near monochrome
- Pale white
- Black trench
- Faint blue glow
- Minimal blood red

## 7. Lighting

Lighting should be dramatic and high-contrast.

Sources:
- Lanterns
- Lightning
- Moonlight
- Fire
- Abyssal glow
- Whale flesh glow
- Reflections on wet deck

Rules:
- Keep player and interactables visible.
- Use shadows to frame horror, not hide mechanics.
- Lightning can reveal hidden shapes briefly.
- Lantern light should feel warm but weak.

## 8. Captain Visuals

The captain is the visual anchor.

### Base Captain

- Dark knit cap.
- Thick gray beard.
- Weathered face.
- Visible scars.
- Long navy-blue coat.
- Tan shearling collar.
- Dark sweater.
- Brown belt and pouch.
- Muddy trousers.
- Heavy boots.
- Long whaling harpoon.

### Early Game

- Scarred but composed.
- Coat worn but mostly intact.
- Controlled posture.
- Practical harpoon.

### Mid Game

- Coat torn.
- Blood-stained sleeves.
- Salt-crusted edges.
- More aggressive idle.
- Upgraded harpoon.

### Late Game

- Wild posture.
- Torn coat.
- Pale exhausted face.
- Whale-bone charms.
- Darker eyes.
- Ritualized harpoon.
- Almost corpse-like silhouette.

## 9. Crew Visuals

Crew should be readable by role.

### First Mate

- Upright posture
- Saber or pistol
- Dark coat
- Moral authority

### Harpooner

- Large silhouette
- Sleeveless or heavy gear
- Harpoons visible
- Confident stance

### Surgeon

- Apron or medical satchel
- Pale colors
- Blood marks

### Carpenter

- Tool belt
- Hammer
- Rolled sleeves

### Cook

- Apron
- Cleaver or ladle
- Rounder silhouette

### Navigator

- Long coat
- Spyglass or charts
- Thin silhouette

### Gunner

- Powder stains
- Heavy gloves
- Cannon tools

### Deckhands

- Simpler clothing
- Varied hats and coats

## 10. Monster Visuals

Monster design principles:
- Huge compared to humans
- Readable attack shapes
- Pale or dark silhouettes
- Visible wounds
- Barnacles, rope, old harpoons
- Not too many tiny details
- Expose weak points clearly

### Blackfin Saint

- Diseased whale body
- Black fin
- Barnacled wounds
- Toxic oil slicks
- False holy shape language
- Pale/gray flesh

### Iron Tusk

- Walrus-like horror
- Massive tusks
- Ice armor
- Iron-like hide
- Chains and old harpoons embedded

### Megalodon

- Giant shark silhouette
- Torn jaws
- Dull glowing eyes
- Fin like black sail
- Fossil scars

### White Whale

- Nearly divine scale
- Pale flesh
- Old scars
- Massive eye
- Too large to fit on screen
- Should feel impossible, not just big

## 11. Animation Principles

### General

- Fewer frames with stronger poses are better than many weak frames.
- Anticipation frames are critical for combat readability.
- Bosses should telegraph clearly.
- Impacts should have shake, flash, debris, and sound.
- Character feet should stay locked to a consistent baseline.
- Attack frames should have enough canvas space for weapons.

### Ship

Animate:
- Rocking with waves
- Sail tension
- Lantern sway
- Rope movement
- Hull cracking
- Fire spread
- Flood water
- Harpoon line tension

### Captain

Animate:
- Heavy idle
- Weighty walk
- Harpoon wind-up
- Harpoon thrust
- Pistol recoil
- Dodge
- Stagger
- Execution
- Repair interaction
- Obsession idle

### Boss

Animate:
- Water bulge before surfacing
- Eye opening
- Tail rise
- Fin pass
- Jaw open
- Weak-point exposure
- Death throes

## 12. Effects

Use pixel-consistent effects:
- Rain streaks
- Spray
- Foam
- Blood splashes
- Wood splinters
- Smoke
- Fire
- Lightning
- Fog bands
- Abyssal glow
- UI flicker

Avoid smooth modern VFX that clash with pixel art unless stylized carefully.

## 13. UI Style

UI materials:
- Weathered paper
- Brass gauges
- Ivory
- Ink
- Blood smears
- Rope knots
- Wax seals
- Torn maps

HUD elements:
- Obsession: blood/ivory compass or carved gauge
- Depth: sounding line descending into black
- Crew: torn roster
- Ship: damage diagram
- Inventory: ship ledger

## 14. Hallucination Visual Rules

At higher Obsession:
- Brief false white fins
- Crew faces distort
- UI pulses
- Whale eye flashes
- Dead crew silhouettes
- Blood appears where none exists
- Map labels change briefly
- Captain sprite can briefly show corrupted/ghostly overlay

Do not make hallucinations visually constant. Their power comes from timing.

## 15. Asset Naming

Use snake_case.

Examples:
- `captain_idle.png`
- `captain_walk.png`
- `captain_attack_harpoon.png`
- `ship_hull_damaged_01.png`
- `blackfin_saint_phase_2.png`
- `ui_obsession_gauge.png`
- `fx_blood_splash_small.png`

## 16. Art Production Priority

Create art in this order:

1. Captain reference lock.
2. Captain idle/walk/attack cleanup.
3. Placeholder ship.
4. Placeholder ocean tiles/effects.
5. Basic deck environment.
6. Ship damage states.
7. Crew placeholders.
8. Test sea beast.
9. Blackfin Saint.
10. Port hub.
11. Region polish.
12. Final production sprites.

The captain should be polished earlier than minor enemies because he is always on screen in deck and port scenes.
