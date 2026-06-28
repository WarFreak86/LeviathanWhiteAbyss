# P2 Stability Pass

This pass hardens existing prototype systems. It does not add port, crew,
Obsession, Depth, save, harpoon-cannon, encounter, or boss gameplay.

## Versioned data boundary

Current runtime JSON must:

- Parse as a JSON object.
- Declare supported `schema_version` 1.
- Contain its required root and record fields.
- Use unique, non-empty record IDs.

The captain animation, ship sections, ship visuals, and deck boarder all use the
same loader and fail with a precise file/field error when malformed.

## Ship behavior-hook visibility

`ShipManager.get_active_behavior_hooks()` exposes the hook attached to every
critical, disabled, or destroyed section. The existing ship HUD lists active hook
IDs beside fire/flooding status so future systems have a visible integration
contract. This does not invent behavior for systems that do not exist yet.

## Pixel-scaling decision

No art or scene scale changed in this pass.

The current 640×360 Deck and Sailing layouts were composed around captain scale
`0.58` and ship scale `0.68`. Changing either value alone would trade fractional
pixel sampling for incorrect collision, camera, HUD, and human/ship proportions.

Recommended later art-layout task:

1. Choose the final internal resolution and gameplay framing.
2. Generate native-size runtime derivatives from the preserved high-resolution
   transparent sources.
3. Use an integer effective display scale.
4. Retune collision shapes and camera framing together.
5. Compare motion captures before replacing current assets.

## Automated test

Run:

```text
res://scenes/debug/data_validation_smoke_test.tscn
```

Expected:

```text
DATA_VALIDATION_SMOKE_TEST: PASS
```

The Phase 6 smoke test additionally verifies that critical/disabled behavior
hooks are exposed and visible in the ship HUD.

## Deferred P2 work

- Splitting captain health/combat/interaction into components should happen with
  the next captain-combat expansion, not as a standalone rewrite.
- Actual consumers for cannons and lower-hold hooks remain blocked by those
  missing gameplay systems. Phase 11 now consumes the harpoon-platform hook.
- Dedicated top-down ship art and final manual captain cleanup remain art tasks.
