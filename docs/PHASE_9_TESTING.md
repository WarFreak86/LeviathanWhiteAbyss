# Phase 9 — Obsession Testing

## Automated check

Run:

```powershell
godot --headless --path leviathan-white-abyss `
  res://scenes/debug/obsession_phase9_smoke_test.tscn
```

The check covers range clamping, every tier boundary, signals, gameplay hooks,
crew pressure, captain damage, HUD updates, debug controls, and the false-whale
hallucination.

## Manual check

1. Enter Sailing or Deck mode.
2. Press `]` to add 10 Obsession and `[` to remove 10.
3. Confirm the HUD value and tier update at 20, 40, 60, and 85.
4. Cross from Focused into Fevered and confirm a brief whale silhouette appears.
5. Open the crew roster with `R` and confirm morale and mutiny risk worsen at
   high Obsession.
6. In Deck mode, confirm higher tiers increase harpoon melee damage.

## Phase 9 boundaries

- Hallucination chance and captain visual IDs remain stable hooks. Phase 11 now
  consumes the harpoon cooldown modifier; final degraded captain art is pending.
- The false whale is a brief non-blocking presentation event. Phase 9 does not
  add dangerous hallucinations, false damage, or randomized unavoidable events.
- Phase 13 preserves Obsession; story-driven gain/reduction events remain later.
