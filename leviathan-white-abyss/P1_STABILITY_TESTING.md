# P1 Stability Pass

This pass adds temporary vertical-slice failure handling without introducing a
checkpoint, revival, permadeath, boss, port, or save system.

## Failure behavior

- A destroyed hull enters `GameState` voyage state `failure`, stops the sailing
  controller, and displays a failure overlay.
- Captain health reaching zero on Deck uses the existing death animation state,
  stops captain and enemy processing, disables the normal Deck exit, and displays
  the same failure overlay.
- The only failure action is **Return to Main Menu**.
- Starting a new voyage clears the temporary failure state.

## Automated checks

Run these scenes from the project root:

```text
res://scenes/debug/scene_regression_smoke_test.tscn
res://scenes/debug/failure_paths_smoke_test.tscn
res://scenes/debug/sailing_phase5_smoke_test.tscn
res://scenes/debug/ship_phase6_smoke_test.tscn
res://scenes/debug/ship_visual_smoke_test.tscn
res://scenes/debug/deck_phase7_smoke_test.tscn
```

Run the captain test script:

```text
res://scenes/debug/captain_phase4_smoke_test.tscn
```

## Manual checklist

1. Launch the main menu and start a new voyage.
2. Confirm the Port placeholder loads and can enter Charted Waters.
3. Confirm the ship accelerates and turns.
4. Use the sailing damage panel to reduce Hull to zero.
5. Confirm the ship stops and the temporary failure overlay appears.
6. Return to the main menu and start another voyage.
7. Enter Deck and confirm movement, dodge, repair, and harpoon attack.
8. Let the boarder reduce captain health to zero.
9. Confirm the death state remains visible, all combat movement stops, and the
   temporary failure overlay appears.

## Remaining vertical-slice blockers

These are intentionally not implemented by this stability pass:

- New Bedford economy, hiring, upgrades, hunt board, and complete port loop
- Versioned save/load and Continue
- Ship-mounted harpoon combat and a test beast
- Blackfin Saint tracking, boss phases, deck breach, rewards, and return loop
- Crew roster, morale, panic, injury, and assignment systems
- Obsession gameplay effects and hallucinations
- Depth atmosphere and danger integration
- Per-section production damage visuals beyond the current four hull stages
- Dedicated top-down or three-quarter sailing ship art
- Final manually cleaned captain and ship production art
