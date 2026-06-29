# QA Test Plan — Leviathan: The White Abyss

## 1. Purpose

This document gives Codex and testers a repeatable checklist for verifying that the project works after each feature.

Every major change should be tested against:
- Startup
- Scene loading
- Core controls
- Save/load
- Ship state
- Crew state
- Obsession and Depth state
- Combat behavior
- UI readability
- Captain sprite/animation integrity

## 2. Basic Smoke Test

Run after every Codex change.

Checklist:
- [ ] Project opens without import errors.
- [ ] Main menu loads.
- [ ] New Game works.
- [ ] Continue does not crash if no save exists.
- [ ] Port scene loads.
- [ ] Sailing scene loads.
- [ ] Deck scene loads.
- [ ] Captain scene loads if implemented.
- [ ] No major console errors.
- [ ] Escape/Pause works.
- [ ] Quit/back navigation works.

## 3. Captain Sprite Import Test

Checklist:
- [ ] Captain sprite files exist in expected folders.
- [ ] PNGs use real transparency.
- [ ] No checkerboard background is baked into the sprites.
- [ ] Idle frames are equal size.
- [ ] Walk frames are equal size.
- [ ] Attack frames are equal size.
- [ ] Boots align to same baseline.
- [ ] Character scale is consistent.
- [ ] Harpoon does not clip.
- [ ] Texture import uses nearest-neighbor filtering.
- [ ] Mipmaps are disabled.
- [ ] Animation metadata matches actual frame count.
- [ ] Sprite does not blur in-game.

## 4. Captain Animation Test

Checklist:
- [ ] Idle animation plays.
- [ ] Idle loops cleanly.
- [ ] Walk animation plays when moving.
- [ ] Walk loops cleanly.
- [ ] Attack animation plays on input.
- [ ] Attack does not loop.
- [ ] Attack returns to idle or walk correctly.
- [ ] Hurt placeholder does not crash if triggered.
- [ ] Death placeholder does not crash if triggered.
- [ ] Animation state does not get stuck.
- [ ] Feet do not jitter heavily.
- [ ] Character does not slide during idle.
- [ ] Character movement and visual facing match.
- [ ] Debug preview can play each animation if implemented.

## 5. Captain Combat Hitbox Test

Checklist:
- [ ] Attack hitbox is disabled by default.
- [ ] Attack hitbox enables only during active frames.
- [ ] Attack hitbox disables during recovery.
- [ ] Hitbox lines up with harpoon tip/shaft.
- [ ] Enemy takes damage only during active frames.
- [ ] Attack cannot hit repeatedly unless intended.
- [ ] Attack recovery creates a readable delay.
- [ ] Attack does not damage through invalid walls/objects unless intended.

## 6. Sailing Test

Checklist:
- [ ] Ship moves forward.
- [ ] Ship turns left/right.
- [ ] Ship acceleration feels gradual.
- [ ] Ship drag slows movement.
- [ ] Wind direction affects movement if implemented.
- [ ] Waves/currents affect movement if implemented.
- [ ] Ship collides with hazards.
- [ ] Camera follows correctly.
- [ ] HUD shows speed.
- [ ] HUD shows wind.
- [ ] HUD shows hull health.
- [ ] HUD shows Obsession.
- [ ] HUD shows Depth.

Edge cases:
- [ ] Ship cannot accelerate to absurd speed.
- [ ] Ship does not spin uncontrollably.
- [ ] Ship does not pass through solid hazards.
- [ ] Ship does not get permanently stuck on minor collision.

## 7. Ship Damage Test

Checklist:
- [ ] Hull can take damage.
- [ ] Mast can take damage.
- [ ] Deck can take damage.
- [ ] Harpoon platform can take damage.
- [ ] Cannons can take damage.
- [ ] Lower hold can take damage.
- [ ] Damage state changes from intact to damaged.
- [ ] Critical threshold works.
- [ ] Disabled/destroyed state works if implemented.
- [ ] Fire status can be added.
- [ ] Flooding status can be added.
- [ ] Repairs restore health.
- [ ] Repair costs apply if resources exist.
- [ ] Repair fails gracefully if resources are missing.
- [ ] HUD updates after damage and repair.

Edge cases:
- [ ] Health does not go below 0.
- [ ] Health does not exceed max unless upgrade allows it.
- [ ] Destroyed ship triggers failure or emergency state.
- [ ] Save/load preserves section damage.

## 8. Deck Test

Checklist:
- [ ] Deck scene loads.
- [ ] Captain appears in correct rugged captain style.
- [ ] Captain moves correctly.
- [ ] Captain attacks.
- [ ] Captain dodges or uses placeholder dodge.
- [ ] Interact prompt appears.
- [ ] Repair station works.
- [ ] Placeholder enemy spawns.
- [ ] Enemy can damage captain.
- [ ] Enemy can be defeated.
- [ ] Crew placeholders appear.
- [ ] Deck HUD updates.

Edge cases:
- [ ] Player cannot walk outside valid deck bounds.
- [ ] Attack cannot be spammed beyond intended timing.
- [ ] Repair cannot occur from across the deck.
- [ ] Dead enemies stop dealing damage.

## 9. Crew Morale Test

Checklist:
- [ ] Crew roster displays.
- [ ] Crew roles load correctly.
- [ ] Overall morale calculates correctly.
- [ ] Ship damage lowers morale.
- [ ] High Obsession lowers morale.
- [ ] High Depth lowers morale.
- [ ] Crew injury lowers morale.
- [ ] Crew death lowers morale.
- [ ] Morale state changes correctly:
  - steady
  - nervous
  - afraid
  - broken
  - mutinous
- [ ] Crew status persists through save/load.

Edge cases:
- [ ] Morale does not go below 0.
- [ ] Morale does not exceed 100 unless explicitly allowed.
- [ ] Dead crew cannot perform tasks.
- [ ] Missing crew are not counted as active.

## 10. Obsession Test

Checklist:
- [ ] Obsession starts at expected value.
- [ ] Obsession increases from debug control.
- [ ] Obsession decreases from debug control.
- [ ] Tier changes at correct thresholds:
  - Rational: 0–19
  - Focused: 20–39
  - Fevered: 40–59
  - Possessed: 60–84
  - Ahab: 85–100
- [ ] HUD updates on value change.
- [ ] HUD updates on tier change.
- [ ] Combat modifiers apply if implemented.
- [ ] Morale drain modifier applies if implemented.
- [ ] Hallucination chance changes with tier.
- [ ] Captain visual variant hook works if implemented.
- [ ] Save/load preserves Obsession.

Edge cases:
- [ ] Obsession does not go below 0.
- [ ] Obsession does not exceed 100.
- [ ] Tier signal does not fire repeatedly when value changes within same tier.

## 11. Depth Test

Checklist:
- [ ] Depth starts at expected value.
- [ ] Depth tier can be changed through debug control.
- [ ] Tier names display correctly:
  - Charted Waters
  - Cold Waters
  - Ísland Waters
  - Old Blood Waters
  - Dead Zone
  - White Abyss
- [ ] Weather intensity changes with Depth.
- [ ] Visual atmosphere changes with Depth.
- [ ] Encounter danger changes with Depth.
- [ ] Morale drain changes with Depth.
- [ ] Save/load preserves Depth.

Edge cases:
- [ ] Depth does not exceed final tier.
- [ ] Depth does not drop below 0.
- [ ] Atmosphere changes are reversible when debug testing lower tiers.

## 12. Harpoon Combat Test

Checklist:
- [ ] Harpoon cannon aims.
- [ ] Harpoon fires.
- [ ] Projectile travels correctly.
- [ ] Harpoon can hit test beast.
- [ ] Harpoon can attach.
- [ ] Harpoon line displays.
- [ ] Line tension updates.
- [ ] Cut-line command works.
- [ ] Weak-point hit is detected.
- [ ] Damage applies.
- [ ] Cooldown works.
- [ ] Beast can die or retreat.

Edge cases:
- [ ] Harpoon does not attach to invalid targets.
- [ ] Cut line clears references safely.
- [ ] Multiple harpoons do not create broken references unless supported.
- [ ] Beast death clears line.

## 13. Port Test

Checklist:
- [ ] New Bedford loads.
- [ ] Tavern opens.
- [ ] Shipyard opens.
- [ ] Market opens.
- [ ] Doctor opens.
- [ ] Church opens.
- [ ] Hunt Board opens.
- [ ] Player can hire crew.
- [ ] Player can repair ship.
- [ ] Player can buy supplies.
- [ ] Player can buy upgrade.
- [ ] Player can accept Blackfin Hunt.
- [ ] Player can leave port.
- [ ] Port save works.
- [ ] Captain appears correctly if port has visible character actor.

Edge cases:
- [ ] Cannot buy without enough resources.
- [ ] Cannot hire invalid crew.
- [ ] Cannot accept unavailable hunt.
- [ ] UI closes cleanly.

## 14. Save/Load Test

Checklist:
- [ ] Manual save at port works.
- [ ] Autosave before boss works.
- [ ] Autosave after boss works.
- [ ] Continue loads correct scene.
- [ ] Ship damage persists.
- [ ] Crew roster persists.
- [ ] Inventory persists.
- [ ] Obsession persists.
- [ ] Depth persists.
- [ ] Story flags persist.
- [ ] Defeated boss flags persist.
- [ ] Captain visual variant persists if implemented.

Edge cases:
- [ ] Missing save does not crash.
- [ ] Corrupt save fails gracefully.
- [ ] Old save version warning or migration works if implemented.
- [ ] Dead crew remain dead after load.

## 15. Blackfin Saint Boss Test

Checklist:
- [ ] Hunt can be accepted.
- [ ] Tracking phase starts.
- [ ] Blood trails appear.
- [ ] False lantern event works.
- [ ] Boss encounter starts.
- [ ] Phase 1 transitions to Phase 2.
- [ ] Boss attacks ship.
- [ ] Harpoon weak points work.
- [ ] Boss damages ship sections.
- [ ] Phase 2 transitions to deck breach.
- [ ] Parasites board ship.
- [ ] Captain can defeat parasites with harpoon attack.
- [ ] Captain animation remains stable during deck breach.
- [ ] Final harpoon opportunity appears.
- [ ] Boss can be defeated.
- [ ] Rewards granted.
- [ ] Obsession increases.
- [ ] Depth increases if intended.
- [ ] Return to port works.

Edge cases:
- [ ] Boss cannot get stuck offscreen.
- [ ] Boss death cannot trigger twice.
- [ ] Rewards cannot duplicate on reload.
- [ ] Deck breach does not break scene transition.

## 16. Regression Test Before Commit

Before committing after a Codex task:

- [ ] Project launches.
- [ ] Main menu works.
- [ ] Port works.
- [ ] Sailing works.
- [ ] Deck works.
- [ ] Captain scene works.
- [ ] Debug controls work.
- [ ] Save/load works.
- [ ] No new major console errors.
- [ ] New feature has been manually tested.

### Phase 8 crew and morale

- [ ] Six crew records load with stable IDs and valid roles.
- [ ] Overall morale appears in Sailing and Deck HUDs.
- [ ] `R` opens and closes the crew roster.
- [ ] Ship damage, tracked low supplies, Obsession, Depth, injury, and death
  lower morale.
- [ ] Steady, nervous, afraid, broken, and mutinous thresholds are reachable.
- [ ] Crew injury and death update the roster without scene errors.
- [ ] Debug morale, injury, and reset controls only appear in debug builds.

### Phase 9 Obsession

- [ ] Obsession clamps between 0 and 100.
- [ ] Rational, Focused, Fevered, Possessed, and Ahab boundaries are exact.
- [ ] `[` and `]` decrease and increase Obsession in debug builds.
- [ ] Sailing and Deck HUDs update value and tier.
- [ ] High Obsession increases captain harpoon melee damage.
- [ ] Crew morale and mutiny risk worsen at higher tiers.
- [ ] Fevered or higher can show the non-blocking false-whale hallucination.
- [ ] Captain visual variants change as hooks without requiring final art.

### Phase 10 Depth

- [ ] Depth clamps between tiers 0 and 5.
- [ ] All six stable tier IDs and display names are correct.
- [ ] `,` and `.` decrease and increase Depth in debug builds.
- [ ] Sailing weather forces intensify at higher Depth.
- [ ] Encounter danger, morale drain, and hallucination chance increase.
- [ ] Sailing palette and fog respond and remain reversible.
- [ ] Sailing and Deck HUDs display the current Depth tier.

### Phase 11 ship harpoon

- [ ] Ship cannon follows aim direction and fires a projectile.
- [ ] Harpoon attaches only to beast hurtboxes or weak points.
- [ ] Weak-point impacts deal increased damage.
- [ ] Tether line, tension gauge, damage over time, cutting, and breaking work.
- [ ] Cooldown and disabled harpoon-platform checks prevent invalid firing.
- [ ] Test beast can move, damage the hull, retreat, and die.
- [ ] `F7` safely spawns one active test beast.

### Phase 12 New Bedford

- [ ] All six port locations open and show their available services.
- [ ] Crew can be viewed and Ada Mercer can be hired once.
- [ ] Supplies, treatment, repairs, counsel, and Reinforced Oak Hull transact.
- [ ] Failed or duplicate transactions consume no coin.
- [ ] Starting inventory is granted once per new game.
- [ ] Blackfin Hunt acceptance stores a stable ID and unlocks Cast Off.
- [ ] Sailing receives the persistent crew, inventory, and ship state.

### Phase 13 save and load

- [ ] Manual saves work only at port.
- [ ] Continue enables only when a save file exists.
- [ ] Full GameState, ship, crew, inventory, hunt, and visual state round-trip.
- [ ] Hired crew, injuries, upgrades, and ship statuses survive loading.
- [ ] Before/after boss autosave entry points write checkpoint reasons.
- [ ] Missing, corrupt, old, future, and invalid-scene saves fail safely.
- [ ] A failed load never partially mutates live state.

### Phase 14 Blackfin Saint

- [ ] Blood, dead fish, and false-lantern tracking clues advance in order.
- [ ] A real harpoon projectile can damage the exposed weak point.
- [ ] Tail slam, dive-and-ram, and toxic spray telegraph before resolving.
- [ ] The Deck breach spawns three parasites and applies visible crew panic.
- [ ] Captain movement, dodge, attack animation, and hit timing remain functional.
- [ ] The final physical weak-point harpoon defeats Blackfin Saint.
- [ ] Victory grants rewards, Obsession, Depth, and stable story flags once.
- [ ] Before- and after-boss autosaves preserve the correct phase.
- [ ] Return to New Bedford delivers Harrow's warning.

### Phase 15 vertical-slice polish

- [ ] Tracking HUD reports the next clue with distance and direction.
- [ ] Boss impact markers and avoided-attack feedback remain readable.
- [ ] Hunt HUD does not overlap navigation, harpoon, condition, or ship status.
- [ ] Release builds hide all debug instructions and the complete debug panel.
- [ ] Panicked crew appear in the roster and can be treated in port.
- [ ] Interrupted `.tmp` and `.bak` saves recover safely.
- [ ] Malformed nested ship or crew data fails before mutating live state.
- [ ] Failure cancels delayed Deck and Sailing scene transitions.
- [ ] Captain baseline alignment and attack frames 2–3 remain exact.

## 17. Bug Report Format

Use this format when reporting bugs to Codex:

```text
BUG TITLE:
Short name.

SEVERITY:
P0/P1/P2/P3

STEPS TO REPRODUCE:
1.
2.
3.

EXPECTED RESULT:
What should happen.

ACTUAL RESULT:
What happens instead.

NOTES:
Console errors, screenshots, related files, or suspected cause.
```

## 18. Severity Definitions

### P0

Game cannot run, project cannot open, save corruption, hard crash.

### P1

Vertical slice blocker, major progression break, boss impossible due to bug.

### P2

Major quality or gameplay issue, but workaround exists.

### P3

Polish, readability, tuning, or minor cleanup.
