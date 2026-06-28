# Phase 8 — Crew Roster and Morale Testing

## Automated check

Run:

```powershell
godot --headless --path leviathan-white-abyss `
  res://scenes/debug/crew_phase8_smoke_test.tscn
```

The check covers roster schema, GameState synchronization, morale penalties,
all five morale states, injury and death, value clamping, and Sailing/Deck UI.

## Manual check

1. Enter Sailing or Deck mode.
2. Confirm the compact HUD shows crew morale and its current state.
3. Press `R` and confirm the ship's company panel lists six crew members.
4. In a debug build, use `Morale -10`, `Injure Crew`, and `Reset Crew`.
5. Damage ship sections and confirm overall morale falls.
6. Confirm the panel can be closed with its button or `R`.

## Phase 8 boundaries

- The initial roster is data-driven but hiring, dismissal, assignments, and
  personal events are later work.
- Food and medicine only cause low-supply penalties once those inventory keys
  exist. This avoids a permanent penalty before the port economy is built.
- Injury treatment is available at port and save/load arrived in Phase 13;
  panic behavior and mutiny events remain later work.
- Morale exposes mutiny risk as a hook; it does not trigger a mutiny yet.
