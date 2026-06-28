# Phase 13 — Save and Load Testing

## Automated check

Run:

```powershell
godot --headless --path leviathan-white-abyss `
  res://scenes/debug/save_phase13_smoke_test.tscn
```

The check uses an isolated test filename and covers full state round-tripping,
hired crew, upgrades, status effects, manual port restrictions, boss autosaves,
Continue availability, atomic cleanup, missing files, corrupt JSON, and old
versions.

## Manual check

1. Start a voyage, prepare the ship in New Bedford, and accept Blackfin Saint.
2. Press `Save` in port and return to the main menu.
3. Confirm `Continue` is enabled and restores the port state.
4. Confirm inventory, crew, injuries, ship health, upgrades, Obsession, Depth,
   and accepted hunt match the saved voyage.
5. Temporarily remove the save and confirm Continue disables safely.

## Save location and compatibility

- Production save: `user://leviathan_vertical_slice_save.json`
- Current `save_version`: `1`
- Writes use a temporary file and short-lived backup before replacement.
- Older and newer unsupported versions are rejected without mutating live state.
- Autosave APIs exist for before/after boss checkpoints; Phase 14 will call them.
