# Phase 5 Testing

## Manual test

1. Start a new voyage and select **Leave for Charted Waters** in New Bedford.
2. Hold `W` and confirm the ship accelerates gradually rather than jumping to speed.
3. Steer with `A` and `D`; confirm the helm is sluggish near rest and stronger while moving.
4. Release the throttle and confirm drag slows the ship while wind and current still
   produce a small drift.
5. Hold `S` and confirm reverse speed remains much lower than forward speed.
6. Strike a rock or floating wreck and confirm the ship slides, loses momentum, and
   does not pass through it.
7. Confirm the camera follows smoothly.
8. Confirm the HUD updates speed, heading, wind, hull, Obsession, and Depth.
9. Confirm **Deck** and **Port** transition without scene errors.

## Automated smoke test

```text
godot --headless --path . res://scenes/debug/sailing_phase5_smoke_test.tscn
```

The smoke test verifies environmental forces, acceleration, maximum speed, steering,
hazard collision, camera activation, and core HUD values.
