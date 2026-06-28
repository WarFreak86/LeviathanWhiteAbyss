# Phase 7 — Deck Scene Testing

## Play test

1. Start the project and enter Charted Waters.
2. Select **Deck**.
3. Move with **WASD** and verify the detailed captain stays anchored at the boots.
4. Attack with **Space**. The harpoon only deals damage on strike frames 2–3.
5. Dodge with **Shift**.
6. Let the boarder reach the captain. Confirm both captain health and deck health fall.
7. Stand by the cracked planks and press **E** to repair the deck.
8. Press **F6** in a debug build to apply 25 deck damage for repeatable repair testing.
9. Use **Return to Sea** and confirm the repaired deck state persists.

## Automated smoke test

Run:

```text
Godot_v4.7-stable_win64_console.exe --headless --path . --scene res://scenes/debug/deck_phase7_smoke_test.tscn
```

Expected output:

```text
DECK_PHASE7_SMOKE_TEST: PASS
```
