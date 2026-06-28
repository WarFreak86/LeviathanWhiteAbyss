# Captain Sprite Processing Tool

`process_captain_sheets.py` deterministically removes the baked checkerboard,
extracts touching source poses, applies one scale per animation, aligns the captain
at his boots, and writes both individual frames and runtime strips.

Run it with the workspace Python runtime and these project-relative arguments:

```text
--source-dir assets/art/characters/captain/source
--spritesheet-dir assets/art/characters/captain/spritesheets
--processed-dir assets/art/characters/captain/processed
```

The tool requires Pillow and NumPy. Always inspect the generated preview sheets
before accepting changed source artwork.
