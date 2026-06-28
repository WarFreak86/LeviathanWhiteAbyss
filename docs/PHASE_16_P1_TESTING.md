# Phase 16 — P1 Fix Testing

## Automated check

Run:

```powershell
godot --headless --path leviathan-white-abyss `
  res://scenes/debug/phase16_p1_smoke_test.tscn
```

The check fires a real harpoon projectile through Godot physics at the final
Blackfin weak point. It also starts both delayed scene transitions, triggers
voyage failure before their timers finish, and verifies that failure remains
authoritative without advancing the boss checkpoint.

## Manual check

1. Reach the final-harpoon phase and confirm body shots pass without attaching.
2. Aim at the glowing flank wound and confirm one real projectile completes the
   hunt.
3. Trigger ship failure during the Deck-breach warning and confirm Deck does not
   replace the failure screen.
4. Clear the parasites, press Return to Harpoon, then trigger captain or ship
   failure during the short delay. Confirm Sailing does not load and the saved
   phase remains `deck_breach`.

## Scope

Only the two Phase 16 P1 findings are addressed here. Save hardening, UI layout,
boss attack avoidability, architecture size, art, audio, and documentation
cleanup remain P2/P3 work.
