# Phase 15 — Vertical Slice Polish Testing

## Automated checks

Run:

```powershell
godot --headless --path leviathan-white-abyss `
  res://scenes/debug/phase15_polish_smoke_test.tscn

godot --headless --path leviathan-white-abyss `
  res://scenes/debug/blackfin_phase14_smoke_test.tscn

godot --headless --path leviathan-white-abyss `
  res://scenes/debug/save_phase13_smoke_test.tscn
```

Together these checks cover release-safe HUD instructions, hidden debug controls,
captain baseline alignment and attack timing, tracking guidance, boss telegraphs,
impact feedback, sound hooks, panic treatment, duplicate-proof rewards, and
recovery from interrupted save replacement.

## Manual vertical-slice check

1. Start a new game and prepare the Leviathan in New Bedford.
2. Save, accept Blackfin Saint, and cast off.
3. Confirm the hunt panel identifies the next sign with distance and direction.
4. Confirm each boss warning is readable before impact and each impact flashes.
5. Confirm the Deck transition pauses briefly on the breach warning.
6. Fight the parasites, check panicked crew in the roster, and return to the gun.
7. Land the final weak-point harpoon and confirm the reward summary.
8. Return to port, read Harrow's warning, treat panic, and repair persistent damage.
9. Return to the menu and Continue from the post-boss autosave.

## Known production boundaries

- Sound cues are emitted as stable hooks; no final audio library is bundled yet.
- Blackfin Saint and parasite visuals remain geometric prototype art.
- Captain hurt and death frames remain safe placeholders.
- Final balancing and production art replacement remain separate content work.
