# Phase 12 — New Bedford Port Testing

## Automated check

Run:

```powershell
godot --headless --path leviathan-white-abyss `
  res://scenes/debug/port_phase12_smoke_test.tscn
```

The check covers all six locations, one-time provisioning, crew viewing and
hiring, supplies, repairs, treatment, counsel, the hull upgrade, Blackfin Hunt
acceptance, transaction refusal, and the cast-off gate.

## Manual check

1. Start a new game and confirm New Bedford opens with the detailed captain.
2. Visit Tavern, Shipyard, Market, Doctor, Church, and Hunt Board.
3. Open the crew ledger and hire Ada Mercer.
4. Buy supplies, repair damaged sections, and install Reinforced Oak Hull.
5. Treat an injured crew member and accept chapel counsel.
6. Accept the Blackfin Hunt and confirm `Cast Off` becomes available.
7. Cast off and confirm Sailing loads with the purchased state intact.

## Phase 12 boundaries

- Locations are readable menu interactions over a simple harbor tableau.
- Only one hire, upgrade, supply package, and hunt are included.
- Complete economy balancing, expanded dialogue, and production port art remain
  later work.
- Save/load was added in Phase 13. The Blackfin contract now unlocks the Phase 14
  hunt encounter.
