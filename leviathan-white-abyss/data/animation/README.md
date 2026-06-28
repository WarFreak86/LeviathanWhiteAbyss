# Animation Data

`captain_animation_data.json` is the canonical runtime contract for the detailed
deck-scale captain.

- `schema_version` supports future metadata migration.
- `asset_status` is `prototype_processed` after the Phase 3 sheets passed
  transparency, baseline, scale, and clipping checks.
- `manual_art_review_required` remains true because deterministic cleanup cannot
  correct pose, face, coat, hand, or harpoon-design drift in source artwork.
- `processing_report` records measured extraction and normalization results.
- `source_file` points to the full-resolution transparent strip retained for
  manual cleanup.
- `file` uses Godot-native `res://` paths.
- `pivot` is measured in source-frame pixels and anchors the captain at his boots.
- `active_hit_frames`, `recovery_frames`, and `can_cancel_after_frame` describe
  combat timing; Phase 4 will consume them when the Captain scene is implemented.

The clean runtime sheets remain prototype assets until the manual review notes in
the processed captain directory are resolved.
