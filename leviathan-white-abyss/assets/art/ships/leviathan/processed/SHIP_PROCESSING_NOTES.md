# Leviathan Ship Processing Notes

## Automated checks passed

- Four expected source files found
- Baked checkerboards replaced with real alpha transparency
- Shared scale applied across every damage stage
- All runtime textures normalized to 160×96
- Bottom-center alignment is consistent
- No runtime texture touches its canvas edge
- Nearest-neighbor project filtering and mipmaps-off import settings

## Visual integration note

The art is side-view while sailing gameplay is top-down. The runtime rotates the
sprite so its left-facing bow points along the ship controller's forward axis.
This is suitable for the prototype and preserves the supplied art, but a dedicated
top-down or three-quarter sailing set would provide more natural turning later.
