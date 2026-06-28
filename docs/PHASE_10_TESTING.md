# Phase 10 — Depth Testing

## Automated check

Run:

```powershell
godot --headless --path leviathan-white-abyss `
  res://scenes/debug/depth_phase10_smoke_test.tscn
```

The check covers all six tiers, clamping, signals, debug controls, weather,
encounter danger, morale, hallucination frequency, atmosphere, and HUD updates.

## Manual check

1. Enter Sailing mode.
2. Press `.` to descend one Depth tier and `,` to ascend one tier.
3. Confirm the HUD and brief center banner show the new tier.
4. Confirm wind/current/wave pressure, fog, and palette intensity increase.
5. Open the crew roster with `R` and confirm morale worsens at deeper tiers.
6. Enter Deck mode and confirm the compact HUD preserves the current Depth.

## Phase 10 boundaries

- Later regions, weather events, encounter tables, and map navigation are not
  built. Phase 10 supplies stable modifiers for those systems.
- Fog and palette shifts are deliberately simple prototype visuals.
- Enemy danger currently scales the existing Deck test enemy. Future encounter
  selection should also respect each enemy's `depth_min` and `depth_max`.
- Phase 13 preserves Depth; story-driven progression remains later work.
