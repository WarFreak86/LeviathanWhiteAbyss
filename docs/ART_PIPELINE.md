# Art Pipeline — Leviathan: The White Abyss

## 1. Purpose

This document defines the recommended art workflow for Leviathan: The White Abyss, especially now that the captain has a more detailed pixel-art direction.

The goal is to avoid broken AI asset imports and keep a consistent game-ready style.

## 2. Recommended Workflow

Use this workflow:

```text
Concept Reference → Sprite Sheet Generation → Cleanup → Frame Normalization → Import → Animation Setup → In-Game Test → Manual Polish
```

Codex should help with:
- Folder setup.
- Metadata.
- Import configuration.
- Sprite sheet slicing.
- Frame padding.
- Animation controllers.
- Hitboxes.
- Debug previews.
- Integration into Godot.

Human/art tool should handle:
- Final cleanup.
- Face consistency.
- Harpoon consistency.
- Important silhouette fixes.
- Palette polish.
- Final animation polish.

## 3. Tool Recommendations

### Aseprite

Best for final pixel art cleanup and animation.

Use for:
- Frame-by-frame corrections.
- Palette control.
- Onion skin.
- Sprite sheet export.
- Transparent PNG export.

### Pixelorama

Free alternative for pixel art.

Use for:
- Sprite cleanup.
- Frame alignment.
- Simple animation export.

### Krita or Photoshop

Useful for larger reference art and paintovers.

Use for:
- Concept art cleanup.
- Larger portraits.
- Color correction.
- Background cleanup.

### Codex

Use for:
- Importing assets.
- Creating Godot animation resources.
- Splitting sprite sheets if consistent.
- Generating metadata.
- Writing debug tools.
- Connecting animation state machines.

## 4. Captain Art Pipeline

### Step 1: Store Reference

Place the selected captain reference here:

```text
assets/art/characters/captain/reference/captain_reference.png
```

### Step 2: Store Raw AI Sheets

Place raw generated sheets here:

```text
assets/art/characters/captain/source/captain_idle_source.png
assets/art/characters/captain/source/captain_walk_source.png
assets/art/characters/captain/source/captain_attack_harpoon_source.png
```

Do not import raw source sheets directly unless they already meet all game-ready requirements.

### Step 3: Clean Transparency

Check whether the checkerboard is baked into the image.

If baked:
- Remove background.
- Restore transparent alpha.
- Clean edge artifacts.
- Export PNG.

### Step 4: Normalize Frames

For each sheet:
- Split frames.
- Align boots.
- Pad to consistent frame size.
- Keep consistent character size.
- Reassemble.

Output:

```text
assets/art/characters/captain/processed/captain_idle_clean.png
assets/art/characters/captain/processed/captain_walk_clean.png
assets/art/characters/captain/processed/captain_attack_harpoon_clean.png
```

### Step 5: Create Metadata

Create:

```text
assets/art/characters/captain/metadata/captain_animation_data.json
```

It should contain:
- File paths
- Frame count
- Frame width
- Frame height
- FPS
- Loop flag
- Pivot
- Hit frames
- Recovery frames

### Step 6: Import to Engine

Godot import settings:
- Nearest filter
- Mipmaps off
- No blur
- No compression artifacts

### Step 7: Connect to Captain Scene

Create or update:

```text
scenes/characters/captain/captain.tscn
scripts/characters/captain_controller.gd
scripts/animation/captain_animation_controller.gd
```

### Step 8: In-Game Test

Test:
- Idle on deck.
- Walk on deck.
- Attack on deck.
- Attack hitbox.
- Hurtbox.
- Port scene display.
- Camera scale.
- Pixel clarity.

## 5. Asset Naming Rules

Use lowercase snake_case.

Good:
```text
captain_idle_clean.png
captain_walk_clean.png
captain_attack_harpoon_clean.png
blackfin_saint_phase_1.png
ship_deck_damaged.png
```

Bad:
```text
CaptainNEWFinal.png
idle animation fixed.png
sprite sheet copy 2.png
```

## 6. Sprite Sheet Rules

Every sprite sheet should have:
- Equal-width frames.
- Equal-height frames.
- Transparent background.
- No baked checkerboard.
- Consistent baseline.
- Consistent scale.
- No clipped weapons.
- No random frame spacing.
- No text labels inside the image.

## 7. Palette Rules

Use a limited but not overly tiny palette.

For the captain:
- Dark navy coat.
- Dirty tan collar.
- Charcoal sweater.
- Weathered skin.
- Gray beard.
- Muddy olive trousers.
- Dark boots.
- Rusted metal.
- Dark wood.

All captain animations should share the same palette.

## 8. Readability Rules

In-game readability beats detail.

At normal gameplay zoom, the player must be able to read:
- Facing direction.
- Attack wind-up.
- Active strike.
- Hurt reaction.
- Idle vs walk.
- Interaction state.

If the sprite looks beautiful zoomed in but muddy in-game, simplify.

## 9. Human Cleanup Checklist

Manual cleanup should focus on:
- Face consistency.
- Beard consistency.
- Harpoon consistency.
- Hands.
- Boots.
- Coat hem.
- Collar shape.
- Removing stray pixels.
- Reducing noise in dark areas.
- Clarifying attack poses.

## 10. Codex Cleanup Prompt

Use this prompt when asking Codex to process sprites:

```text
Process the captain sprite sheets for game use.

Input files are in:
assets/art/characters/captain/source/

Output cleaned files to:
assets/art/characters/captain/processed/

Requirements:
- Preserve pixel-art style.
- Remove baked checkerboard backgrounds if present.
- Create real transparent PNGs.
- Split each sheet into equal frames.
- Normalize each frame to consistent dimensions.
- Align boots to the same baseline.
- Keep the character scale consistent.
- Do not clip the harpoon.
- Reassemble clean horizontal sprite sheets.
- Create captain_animation_data.json with frame size, frame count, FPS, loop settings, pivot, and attack hit frames.
- Do not change unrelated files.
- Summarize any frames that need manual art cleanup.
```

## 11. Final Art Rule

AI-generated sprites are acceptable for prototype and early vertical slice, but the final commercial game should receive manual cleanup in Aseprite or equivalent.

The art direction is too important to leave fully unedited.
