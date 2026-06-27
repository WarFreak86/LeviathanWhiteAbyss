# Sprite Import and Animation Spec — Captain

## 1. Purpose

This document defines how to convert the rugged captain art into usable game sprites.

The generated art direction is visually correct, but AI-generated sprite sheets often need processing before they are game-ready. This spec tells Codex what to check, clean, import, and connect.

## 2. Target Asset Location

Use this structure:

```text
assets/art/characters/captain/
  reference/
    captain_reference.png
  source/
    captain_idle_source.png
    captain_walk_source.png
    captain_attack_harpoon_source.png
  spritesheets/
    captain_idle.png
    captain_walk.png
    captain_attack_harpoon.png
  processed/
    captain_idle_clean.png
    captain_walk_clean.png
    captain_attack_harpoon_clean.png
  metadata/
    captain_animation_data.json
```

## 3. Recommended Frame Sizes

Because the captain is detailed and uses a long harpoon, do not force every animation into the same narrow frame.

Recommended:

```text
Idle: 96x128 or 128x160
Walk: 96x128 or 128x160
Attack: 160x128, 192x128, or 192x160
```

If using Godot AnimatedSprite2D, separate animations can have separate sprite sheets and frame sizes.

If using one unified atlas, choose the largest required frame size and pad smaller animations.

## 4. Frame Counts

Recommended minimum:

```text
Idle: 4 frames
Walk: 6 frames
Attack: 6 frames
```

Preferred later:

```text
Idle: 6 frames
Walk: 8 frames
Attack: 8 frames
Hurt: 3 frames
Dodge: 5 frames
Death: 8 frames
Repair: 6 frames
```

## 5. FPS and Looping

```json
{
  "idle": {
    "fps": 5,
    "loop": true
  },
  "walk": {
    "fps": 8,
    "loop": true
  },
  "attack_harpoon": {
    "fps": 10,
    "loop": false
  },
  "hurt": {
    "fps": 8,
    "loop": false
  },
  "death": {
    "fps": 8,
    "loop": false
  }
}
```

## 6. Pivot / Origin

Recommended pivot:
- Bottom center of the boots.

For a 96x128 frame:
```text
pivot_x = 48
pivot_y = 120
```

For a 128x160 frame:
```text
pivot_x = 64
pivot_y = 150
```

For wider attack frames, keep the pivot under the captain’s boots, not centered on the whole image if the harpoon extends far forward.

Example for 192x128 attack frame:
```text
pivot_x = 64 or 72 depending on character placement
pivot_y = 120
```

The character’s feet should stay locked to the same ground line across frames.

## 7. Transparency Cleanup

Before importing, verify:

- PNG uses real alpha transparency.
- Checkerboard background is not baked into the pixels.
- No white or gray background remains.
- No semi-transparent ghost artifacts around the sprite.
- No frame boundary artifacts.

If the checkerboard is baked into the image:
1. Remove background in an image editor or script.
2. Clean edges manually if needed.
3. Re-export as transparent PNG.
4. Verify alpha channel.

## 8. Frame Normalization

For each animation sheet:

- Detect or manually define frame count.
- Split into equal frame cells.
- Crop only if safe.
- Pad every frame to the same dimensions.
- Align boots to same baseline.
- Align body mass consistently.
- Ensure harpoon is not clipped.
- Reassemble into clean horizontal sprite sheet.

Do not crop each frame independently without re-padding. That will cause jitter in animation.

## 9. Hitbox and Hurtbox Guidance

### Idle/Walk Hurtbox

Hurtbox should cover:
- Torso
- Head
- Legs

Do not include the full harpoon in the captain hurtbox.

Suggested:
```text
x: -20 to 20
y: -110 to 0
```

Actual values depend on final frame scale.

### Attack Hitbox

Harpoon attack should have a separate hitbox active only during strike frames.

For a 6-frame attack:
- Frame 0: inactive
- Frame 1: inactive / wind-up
- Frame 2: active startup
- Frame 3: active main hit
- Frame 4: late active or recovery
- Frame 5: inactive recovery

Suggested data:

```json
{
  "attack_harpoon": {
    "active_hit_frames": [2, 3],
    "recovery_frames": [4, 5],
    "can_cancel_after_frame": 5
  }
}
```

## 10. Animation Metadata Example

Path:
```text
assets/art/characters/captain/metadata/captain_animation_data.json
```

Example:

```json
{
  "character_id": "captain",
  "scale_profile": "detailed_deck_sprite",
  "animations": {
    "idle": {
      "file": "captain_idle_clean.png",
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
      "file": "captain_walk_clean.png",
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
      "file": "captain_attack_harpoon_clean.png",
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

## 11. Godot Import Settings

For every pixel-art captain texture:

```text
Filter: Nearest
Mipmaps: Off
Repeat: Disabled
Compression: Lossless or uncompressed if needed
```

Project-level recommendation:
- Set default texture filter to nearest for 2D pixel art.

## 12. Godot Scene Setup

Suggested scene:

```text
scenes/characters/captain/captain.tscn
```

Suggested nodes:

```text
CaptainCharacterBody2D
  AnimatedSprite2D
  CollisionShape2D
  Hurtbox
    CollisionShape2D
  AttackHitbox
    CollisionShape2D
  AnimationStateController
```

The `AttackHitbox` should be disabled by default and enabled only on active attack frames.

## 13. Animation State Rules

States:
- idle
- walk
- attack_harpoon
- hurt
- death
- interact
- repair
- dodge

Basic transitions:
- idle → walk when movement input exists
- walk → idle when movement input stops
- idle/walk → attack_harpoon when attack pressed
- attack_harpoon → idle after animation completes
- any non-death state → hurt when damaged
- any state → death when health <= 0

Attack should lock movement briefly unless design later allows advanced canceling.

## 14. Deck Scale

The captain should be readable on deck without filling too much of the screen.

Test:
- Place captain beside crew.
- Place captain beside deck rail.
- Place captain beside repair station.
- Place captain beside parasite enemy.
- Confirm he feels human-scale but important.

## 15. Port Scale

In port scenes, the same sprite can be used with slightly larger camera framing. Avoid scaling with blur.

Use nearest-neighbor integer scaling where possible:
- 1x
- 2x
- 3x

Avoid fractional scale such as 1.37x unless the engine preserves pixel clarity.

## 16. Known Limitations of AI Sprite Sheets

Generated sprite sheets may look good but may not animate cleanly.

Common cleanup tasks:
- Redraw face consistency.
- Redraw harpoon consistency.
- Align boots.
- Remove baked background.
- Separate frames manually.
- Reduce noise.
- Fix coat shape.
- Standardize light direction.
- Fix missing hands/fingers.

These cleanup tasks are normal and should be expected.

## 17. Acceptance Checklist

A captain animation is accepted when:

- [ ] It has real transparency.
- [ ] It has no checkerboard background.
- [ ] It has consistent frame size.
- [ ] It has consistent ground line.
- [ ] It has consistent character scale.
- [ ] The harpoon does not clip.
- [ ] The animation loops cleanly if needed.
- [ ] The attack hitbox lines up with the visual strike.
- [ ] Godot imports it with nearest-neighbor filtering.
- [ ] It is connected to the captain scene.
- [ ] It works in deck gameplay.
- [ ] It works in port scenes if used there.
