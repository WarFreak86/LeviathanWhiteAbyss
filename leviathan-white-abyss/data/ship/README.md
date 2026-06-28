# Ship Section Data

`ship_sections.json` is the Phase 6 source of truth for ship-section health,
critical thresholds, repair costs, zero-health states, and behavior-hook IDs.

- `zero_health_state` is `disabled` for equipment and `destroyed` for structural sections.
- `critical_behavior_hook` and `disabled_behavior_hook` are stable IDs emitted by
  `ShipManager`; later systems can react without hardcoding content into the manager.
- `status_effects` defines deterministic prototype damage ticks for fire and flooding.
- Runtime health and active statuses are mirrored into `GameState.ship_state`.
