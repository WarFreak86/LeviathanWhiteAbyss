# P3 Stability Pass

This pass performs minor cleanup without changing game balance, art assets, stable
IDs, or vertical-slice scope.

## Changes

- Captain preview and Deck damage debug keys use named Input Map actions.
- The Deck repair prompt appears only while the captain is within interaction
  range and hides on death or departure.
- Stale Phase 1 build labels now describe the current vertical-slice prototype.
- Python cache and accidental editor-user directories are ignored.
- The unused textureless Deck light node was removed.

## Debug controls

- `1` — captain idle
- `2` — captain walk
- `3` — captain harpoon attack
- `4` — captain hurt
- `5` — captain death
- `0` — captain revive
- `F6` — damage Deck by 25 in debug builds

## Intentionally unchanged

- Raw captain source filenames remain unchanged because processing reports and
  tooling preserve their provenance.
- No export preset is added until a target platform/build request exists.
- Captain and ship display scales remain governed by the documented P2 art-layout
  decision.

## Regression

`DECK_PHASE7_SMOKE_TEST` verifies the repair prompt is hidden out of range and
visible in range. Run the complete scene and Phase 4–7 suite after this pass.
