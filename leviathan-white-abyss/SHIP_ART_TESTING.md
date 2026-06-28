# Leviathan Ship Art Testing

1. Enter Charted Waters and confirm the detailed Leviathan art replaces the
   placeholder polygon vessel.
2. Confirm the left-facing source bow points forward after runtime rotation.
3. Confirm the sprite remains crisp and the wake trails from the stern.
4. Use **DEBUG DAMAGE** with Hull selected:
   - Above 85%: base
   - 60–84%: light damage
   - 21–59%: heavy damage
   - 0–20%: critical damage
5. Repair the Hull and confirm stages reverse without scale or position jumps.
6. Strike rocks and confirm the enlarged collision shape prevents the visible hull
   from passing deeply through hazards.

Automated test:

```text
godot --headless --path . res://scenes/debug/ship_visual_smoke_test.tscn
```
