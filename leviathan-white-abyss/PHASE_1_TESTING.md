# Phase 1 Testing

1. Open `project.godot` in Godot 4.7 Stable.
2. Run the project. The main menu should appear at a 16:9 aspect ratio.
3. Select **New Voyage**.
4. Follow the placeholder route:
   **New Bedford → Charted Waters → Ship Deck → Charted Waters → New Bedford**.
5. Confirm **Continue** enables only when a valid save file exists; **Options**
   remains disabled rather than failing.
6. Confirm the Output panel contains no script, scene, or missing-resource errors.

The Underwater placeholder can be opened directly in the editor, but it is intentionally
excluded from the playable route until the core sailing and deck systems are stable.
