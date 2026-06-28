# Crew Data

`crew_members.json` defines the six-person Blackfin vertical-slice roster and the
Phase 8 morale rules.

The starting roster contains:

- First Mate
- Harpooner
- Carpenter
- Surgeon
- Two Deckhands

Crew IDs are stable save-facing IDs. Valid future roles remain `first_mate`,
`harpooner`, `surgeon`, `carpenter`, `cook`, `navigator`, `gunner`, and
`deckhand`.

Overall morale is derived from active crew morale, ship damage, explicitly tracked
low supplies, Obsession, Depth, injuries, and deaths. Empty inventory does not
count as low supplies until the relevant resource key exists; this prevents the
placeholder port from applying an unavoidable penalty before an economy exists.
