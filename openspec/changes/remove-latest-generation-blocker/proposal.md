## Why
Phase 1 can exhaust all distance attempts because a previously spawned floating blocks its upward candidates. Resume using the latest actual blocker removal strategy validated in the Python simulation.
## What Changes
Record monotonic spawn order on Floating metadata. On exhausted Phase 1 searches remove the latest actual upward blocker except the continuity origin and current tip, then retry the same radius and search RNG/skip state. Keep carry constraints but restrict continuity origin to Phase 1.
## Capabilities
### New Capabilities
- `floating-generation`: deterministic blocker removal and Phase 1 continuity.
### Modified Capabilities
None.
## Impact
Generator and MainPathChain scripts, headless regression checks. Existing gaps, weights and Phase 2 placement remain unchanged. Under the current main-path construction, the user verified that removed blockers are phase2 platforms and the existing main path remains reachable. Generation takes place outside the visible window.
