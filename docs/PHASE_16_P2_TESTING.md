# Phase 16 — P2 Stability Testing

## Automated checks

Run:

```powershell
godot --headless --path leviathan-white-abyss `
  res://scenes/debug/phase16_p2_smoke_test.tscn

godot --headless --path leviathan-white-abyss `
  res://scenes/debug/save_phase13_smoke_test.tscn
```

These checks cover avoidable marked boss attacks, on-screen boss tuning,
non-overlapping hunt HUD placement, complete release debug-panel hiding, and
pre-mutation rejection of malformed nested ship and crew save data.

## Manual checks

1. During dive-and-ram or toxic spray, leave the red impact marker before the
   warning ends and confirm no ship damage occurs.
2. During tail slam, move outside the Saint's immediate radius.
3. Confirm the boss remains close enough to read and harpoon.
4. Confirm the hunt panel no longer covers the navigation, harpoon, condition,
   or ship-status panels.
5. Run a non-debug build and confirm no empty debug panel remains.

## P2 items intentionally left

- Production audio requires an approved audio library; stable sound hooks exist.
- Blackfin, parasite, captain hurt/death, and top-down ship production art remain
  asset work.
- Fractional captain scaling requires an approved resampling or camera-scale
  decision to preserve the detailed protagonist direction.
- Large-manager refactors are deferred because they are higher-risk than the
  contained vertical-slice stability fixes.
