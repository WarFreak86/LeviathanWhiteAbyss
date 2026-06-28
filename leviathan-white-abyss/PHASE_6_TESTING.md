# Phase 6 Testing

## Manual test

1. Enter Charted Waters in a debug build.
2. Use the **DEBUG DAMAGE** selector to choose each ship section.
3. Press **Damage 25** and confirm its health and state update.
4. Drive Hull, Mast, and Harpoon to critical and zero health; confirm their state
   labels become critical, destroyed, or disabled as configured.
5. Damage the Mast and confirm acceleration, steering, and maximum speed decline.
6. Press **Repair 25** and confirm health never exceeds its configured maximum.
7. Toggle **Fire** and **Flood**; confirm the status line updates and affected
   section health decreases over time.
8. Press **Clear Status** and confirm both status effects stop.
9. Strike a sailing hazard and confirm the Hull loses health.
10. Leave for Deck or Port and return; confirm the ship snapshot persists.

## Automated smoke test

```text
godot --headless --path . res://scenes/debug/ship_phase6_smoke_test.tscn
```

The smoke test covers all six data records, repair costs, damage states, critical
and disabled hooks, mast performance penalties, fire ticks, flooding persistence,
HUD status, GameState synchronization, and hull destruction.
