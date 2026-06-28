# Leviathan Ship Art

The supplied ship images are side-view damage stages with the bow facing left.
They are normalized to 160×96 with one shared scale and bottom-center anchor.

- `source/` preserves untouched opaque exports.
- `spritesheets/` contains full-resolution transparent cleanup images.
- `processed/` contains the four Godot runtime textures.
- `processed/frames/` and `processed/previews/` are review-only.

The sailing scene rotates the visual 90 degrees so the bow matches the controller's
local forward direction. Damage thresholds live in `res://data/ship/ship_visuals.json`.
