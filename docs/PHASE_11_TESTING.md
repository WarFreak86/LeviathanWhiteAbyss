# Phase 11 — Ship Harpoon Testing

## Automated check

Run:

```powershell
godot --headless --path leviathan-white-abyss `
  res://scenes/debug/harpoon_phase11_smoke_test.tscn
```

The check covers firing, projectile travel, weak-point impact, tether rendering,
tension, damage over time, cutting, breaking, cooldown, platform disablement,
beast attacks, retreat, death, HUD state, and input mappings.

## Manual check

1. Enter Sailing mode and press `F7` to spawn Scarback.
2. Aim with the mouse and press `Space` to fire.
3. Aim for the visible rust-red weak point near the beast's head.
4. Watch the tether and tension gauge while ship and beast separate.
5. Press `X` to cut the line.
6. Allow Scarback near the ship and confirm it damages the hull.
7. Damage it until it retreats or dies.

## Phase 11 boundaries

- Scarback is a mechanical test beast, not production monster content.
- The cannon uses keyboard fire with mouse aim; controller aiming is later work.
- Tether physics are represented by tension and break rules, not rope physics.
- No cannon, boss, rewards, loot, or Blackfin Saint behavior is added here.
