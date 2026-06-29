# Captain Processing Notes

## Phase 3 result

The three supplied AI sheets were classified, given canonical source names, and
processed as:

- `captain_idle_source.png` → four-frame idle
- `captain_walk_source.png` → six-frame walk
- `captain_attack_harpoon_source.png` → six-frame harpoon attack

The raw files remain untouched in `source/`. Canonical transparent source strips
are in `spritesheets/`, normalized runtime strips are in this directory, and
individual review frames are under `frames/`.

## Automated checks passed

- Real RGBA transparency; baked checkerboard removed
- Four idle, six walk, and six attack frames
- Idle/walk frames normalized to 128×160
- Attack frames normalized to 192×160
- Bottom-center body anchor aligned near y=150
- No output frame touches its canvas edge
- Harpoon remains inside every runtime frame
- Shared scale is used within each animation strip

## Manual art review still required

- Faces, beard clusters, coat tears, hands, and harpoon construction drift between
  some source poses.
- The walk poses require an animator to confirm that the six-frame loop has a
  convincing contact/pass cycle rather than repeated forward steps.
- Attack source poses four and five overlap in the supplied sheet. The processing
  tool separates their touching silhouettes, but the transition and harpoon tip
  should receive a manual pixel-art pass.
- The attack follow-through should be reviewed in motion before final hit and
  recovery frames are approved.

These limitations do not block prototype Captain-scene integration, but the sheets
are not final commercial art.
