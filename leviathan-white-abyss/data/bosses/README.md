# Boss Data

`blackfin_saint.json` defines the vertical-slice boss using stable ID
`blackfin_saint`.

Required fields follow `docs/DATA_SCHEMAS.md`. Phase-specific tuning adds:

- `attack_profiles` — telegraph, target ship section, damage, cooldown, avoidance
  mode, and hit radius for each attack ID.
- `deck_breach_health_ratio` — surface-health threshold that starts Deck mode.
- `telegraph_duration` — response window before an attack resolves.
- `tracking_clues` — stable ordered IDs for the three hunt landmarks.
- `victory_morale_change` — crew consequence applied with victory rewards.

Supported Phase 16 avoidance modes:

- `proximity` — misses when the ship clears the boss-centered radius.
- `target_snapshot` — marks the ship's position and misses if the ship leaves the
  marked radius before impact.

Boss phase IDs are `tracking`, `surface_fight`, `deck_breach`, `final_harpoon`,
and `defeated`. These IDs are save-facing and must not be renamed.
