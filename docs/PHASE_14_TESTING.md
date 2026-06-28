# Phase 14 — Blackfin Saint Testing

## Automated check

Run:

```powershell
godot --headless --path leviathan-white-abyss `
  res://scenes/debug/blackfin_phase14_smoke_test.tscn
```

The check covers the three tracking clues, pre-boss autosave, boss spawning,
telegraphed ship damage, weak-point damage, the deck-breach threshold, three
parasites, crew panic, captain attack animation, final harpoon, rewards,
Obsession and Depth consequences, post-boss autosave, the return-to-port gate,
and the First Mate warning.

## Manual check

1. Accept the Blackfin Hunt in New Bedford and cast off.
2. Sail through the blood trail, dead fish patch, and false lantern in order.
3. Fight the Blackfin Saint and confirm each attack displays a warning before
   damaging the named ship section.
4. Harpoon the exposed wound until the deck breach begins.
5. Kill all three parasites with the captain and confirm the return button stays
   locked until the deck is clear.
6. Return to the harpoon gun and hit the exposed wound once more.
7. Confirm rewards, Obsession, Depth, persistent ship damage, and the Port button.
8. Return to New Bedford and confirm Harrow's warning appears.

## Phase 14 boundaries

- The boss and parasites use readable geometric placeholder art.
- Tracking clues are fixed encounter landmarks, not a general tracking system.
- The three attacks use deterministic rotation for reliable testing.
- Crew panic is a persistent status treatable by the New Bedford doctor.
- The trophy upgrade is unlocked as a story flag; its production upgrade content
  belongs to vertical-slice polish.
