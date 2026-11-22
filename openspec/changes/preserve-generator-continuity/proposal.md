# Proposal
## Why
Window-top filtering omits previous phase2 disks which can overlap the next session. Preserve obstacles relative to the generated main-path endpoint instead.
## What Changes
- Return successfully placed phase2 platforms.
- Collect continuity from phase results: reverse main-path traversal with break, phase2 traversal with continue.
- Reuse the fixed grid and use BOT_EXTRA for current-result collection; previous highs serve only as next-generation collision obstacles.
## Capabilities
### New Capabilities
- `generator-continuity`: Preserve nearby obstacles and select the highest platform between generation sessions.
### Modified Capabilities
None.
## Impact
FloatingGenerator2 and PairGapFiller, a headless regression check, and OpenSpec setup. Keep Guideliner end_dir and existing generate(init) flow.
