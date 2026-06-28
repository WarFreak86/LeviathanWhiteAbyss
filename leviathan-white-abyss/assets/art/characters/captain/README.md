# Captain Art Staging

The rugged, detailed whaling captain is the official protagonist direction.

- `reference/` — approved visual reference
- `source/` — raw working sheets; never import blindly
- `spritesheets/` — normalized animation sheets
- `processed/` — cleaned, transparent game-ready output
- `metadata/` — source-side processing notes

Runtime animation metadata lives at
`res://data/animation/captain_animation_data.json`, giving gameplay code one
canonical contract. Phase 3 processed the supplied source sheets for prototype use;
manual limitations are recorded in `processed/CAPTAIN_PROCESSING_NOTES.md`.
