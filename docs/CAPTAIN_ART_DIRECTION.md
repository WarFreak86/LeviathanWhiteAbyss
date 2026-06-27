# Captain Art Direction — Leviathan: The White Abyss

## 1. Purpose

This document defines the official protagonist visual direction for Leviathan: The White Abyss.

The captain is the emotional center of the game. His sprite must sell the entire concept: a ruined whaling captain whose body, ship, and soul are being dragged toward the White Abyss.

## 2. Final Visual Direction

The captain should look like a rugged older whaling captain / harpooner, not a clean pirate or cute game mascot.

Key traits:
- Older adult man.
- Thick gray beard and mustache.
- Weathered, scarred, tired face.
- Deep-set eyes and heavy brow.
- Dark knit cap.
- Long worn navy-blue coat.
- Tan fur/shearling collar and lining.
- Dark ribbed sweater or turtleneck.
- Brown belt with metal buckle.
- Brown utility pouch.
- Muddy olive/brown trousers.
- Heavy dark boots.
- Long wooden whaling harpoon with metal head and lower hook.

Mood:
- Cold.
- Exhausted.
- Dangerous.
- Bitter.
- Practical.
- Haunted.
- Believable in a 19th-century maritime survival-horror world.

## 3. What This Replaces

This direction replaces the earlier small placeholder style.

Do not treat the captain as:
- A tiny chibi sprite.
- A generic pirate.
- A cheerful sailor.
- A clean heroic adventurer.
- A cartoon mascot.
- A modern fisherman.
- A fantasy knight with nautical accessories.

The captain should feel like he has spent decades in salt, blood, rain, and grief.

## 4. Silhouette Requirements

The silhouette should be recognizable even in darkness.

Required silhouette elements:
- Rounded dark knit cap.
- Large beard mass.
- Broad coat shoulders.
- Heavy long coat shape.
- Ragged coat hem.
- Thick boots.
- Tall harpoon.

The harpoon is important. It should create a vertical or diagonal shape that makes the captain recognizable in a lineup.

## 5. Color Palette

Recommended colors:

### Main Coat

- Dark navy
- Desaturated blue-gray
- Almost-black shadow blue

### Collar/Lining

- Dirty tan
- Weathered beige
- Salt-stained brown

### Sweater

- Charcoal
- Black-green gray
- Deep ribbed shadow

### Skin

- Weathered light skin tone
- Red-brown scars
- Cold shadow tones

### Beard

- Dark gray
- Salt gray
- Light gray highlight

### Pants

- Muddy olive
- Brown-gray
- Dark khaki

### Boots

- Dark brown
- Near-black leather
- Mud highlights

### Harpoon

- Dark wood shaft
- Rusted iron fittings
- Dull steel blade
- Blackened metal shadows

Avoid bright saturated colors. The captain should look like he belongs in a storm.

## 6. Sprite Scale

Recommended final sprite sizes:

```text
Idle/Walk frame: 96x128 or 128x160
Attack frame: 160x128, 192x128, or wider
Port/dialogue display: can use same base sprite or larger portrait
```

Do not force the detailed sprite into 32x48 unless building a temporary low-detail gameplay placeholder.

## 7. Animation Set

### Required for Vertical Slice

Minimum:
- Idle
- Walk
- Harpoon attack
- Hurt
- Death or downed
- Interact/repair

### Strongly Recommended

- Dodge
- Pistol shot
- Command/rally
- Harpoon throw
- Climb/brace
- Obsession idle
- Low-health stagger
- Overboard/fall reaction

### Later

- Diving suit idle
- Diving suit walk
- Diving suit attack
- Final harpoon
- Mutiny execution
- Ahab state idle

## 8. Idle Animation Direction

The idle should not be cheerful or bouncy.

Idle movement:
- Slow breathing.
- Slight shoulder rise.
- Coat hem barely moving.
- Hand tightening on harpoon.
- Subtle head tilt.
- Minor beard movement.
- Heavy stillness.

Frame count:
- 4 to 6 frames

FPS:
- 4 to 6 FPS

Loop:
- Yes

## 9. Walk Animation Direction

The walk should feel heavy and deliberate.

Walk movement:
- Weighty boots.
- Slight forward hunch.
- Coat sway.
- Belt pouch movement.
- Arms restrained.
- Harpoon carried carefully if equipped.
- No energetic running bounce unless in separate sprint/dodge animation.

Frame count:
- 6 to 8 frames

FPS:
- 7 to 10 FPS

Loop:
- Yes

## 10. Harpoon Attack Direction

The harpoon attack should feel brutal and committed.

Attack phases:
1. Ready stance.
2. Wind-up.
3. Forward commitment.
4. Active thrust/strike.
5. Follow-through.
6. Recovery.

Frame count:
- 6 to 8 frames

FPS:
- 9 to 12 FPS

Loop:
- No

Important:
- Attack frames need extra width so the harpoon does not clip.
- The hitbox should only be active during the thrust/strike frames.
- Recovery should create a clear vulnerability window.
- The attack should visually communicate weight.

## 11. Obsession Visual Progression

The captain should degrade over the story.

### Act I / Rational

- Coat mostly intact.
- Controlled posture.
- Practical harpoon.
- Face tired but sane.

### Act II / Focused-Fevered

- More salt stains.
- Darker eyes.
- More torn coat.
- Harpoon upgraded.
- Slightly more aggressive stance.

### Act III / Possessed

- Blood on sleeves.
- Wild posture.
- More scars or bandages.
- Whale-bone charms.
- Trembling idle.
- More violent attack anticipation.

### Act IV / Ahab

- Pale face.
- Torn coat.
- Ghostlike posture.
- Ritualized harpoon.
- Almost corpse-like silhouette.
- The captain should feel like he has become part of the abyss.

## 12. Portrait Direction

If portraits are created, they should match the sprite exactly.

Portrait traits:
- Close-up of scarred face.
- Heavy gray beard.
- Knit cap.
- Fur collar.
- Cold eyes.
- Salt-cracked skin.
- Rain or blood optional depending on scene.

Portrait variants:
- Neutral
- Angry
- Exhausted
- Haunted
- Obsession
- Wounded
- Final Ahab

## 13. Common AI Sprite Problems to Fix

AI-generated sprite sheets often have issues.

Check for:
- Baked checkerboard background.
- Different character size per frame.
- Different face between frames.
- Harpoon changing shape.
- Boots not aligned to same baseline.
- Missing alpha transparency.
- Frame spacing inconsistent.
- Weapon clipping.
- Too much detail causing unreadability.
- Extra ghost pixels.
- Blurry scaling.
- Inconsistent light direction.

Codex should not blindly import AI sheets without preprocessing.

## 14. Game-Ready Requirements

Before an animation is considered ready:

- Transparent PNG.
- No baked background.
- Consistent frame dimensions.
- Consistent ground line.
- Consistent character scale.
- Consistent character design.
- No clipped harpoon.
- Clear readable silhouette.
- Pixel-art import settings confirmed.
- Hitbox/hurtbox notes documented.
- Frame count and FPS documented.

## 15. Suggested File Names

```text
assets/art/characters/captain/reference/captain_reference.png
assets/art/characters/captain/spritesheets/captain_idle.png
assets/art/characters/captain/spritesheets/captain_walk.png
assets/art/characters/captain/spritesheets/captain_attack_harpoon.png
assets/art/characters/captain/spritesheets/captain_hurt.png
assets/art/characters/captain/spritesheets/captain_death.png
assets/art/characters/captain/spritesheets/captain_dodge.png
assets/art/characters/captain/spritesheets/captain_obsession_idle.png
assets/art/characters/captain/processed/captain_idle_clean.png
assets/art/characters/captain/processed/captain_walk_clean.png
assets/art/characters/captain/processed/captain_attack_harpoon_clean.png
```

## 16. Codex Implementation Goal

Codex should first integrate the captain into the vertical slice as a working player character. Perfect final art can come later.

Priority:
1. Import clean idle/walk/attack sheets.
2. Create animation data.
3. Add AnimatedSprite2D or equivalent controller.
4. Align pivot to boots.
5. Add collision/hurtbox.
6. Add attack hitbox timing.
7. Test on deck.
8. Test in port.
9. Document limitations.
