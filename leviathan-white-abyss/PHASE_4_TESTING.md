# Phase 4 Testing

1. Open `res://scenes/characters/captain/captain_preview.tscn`.
2. Run the current scene with Godot 4.7.
3. Move with WASD and attack with Space.
4. Use debug keys:
   - `1` idle
   - `2` walk
   - `3` harpoon attack
   - `4` hurt placeholder
   - `5` death placeholder
   - `0` revive
5. Confirm the harpoon-hitbox label becomes active only on zero-based attack
   frames 2 and 3.
6. Confirm attack, hurt, and death lock movement.
7. Confirm attack and hurt return to idle, while death remains locked until revive.
8. Confirm facing left mirrors both the captain and attack hitbox.
9. Confirm the sprite remains sharp, grounded at the boots, and unclipped.

For the automated timing and state smoke test, run:

```text
godot --headless --path . --script res://scripts/debug/captain_phase4_smoke_test.gd
```
