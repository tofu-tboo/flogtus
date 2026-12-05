## ADDED Requirements
### Requirement: Stable creation order
The generator SHALL assign increasing spawn_order metadata only on first placement and retain it across carry cycles.
#### Scenario: New spawn after carry
- **WHEN** old floatings are reinserted and another floating is placed
- **THEN** the new order exceeds previous orders and old orders are unchanged
### Requirement: Recover from exhausted searches
Phase 1 SHALL collect blockers only for finite upward candidates and remove the newest eligible blocker after all distance attempts fail. The continuity origin and tip SHALL be protected. Retry SHALL retain sampled radius, initial RNG state and search skip. If no eligible blocker exists, Phase 1 SHALL terminate the search normally.
#### Scenario: Latest blocker removed
- **WHEN** multiple eligible floatings block an exhausted search
- **THEN** the greatest spawn_order floating is removed from grid, carry and current path before retry and queued for deletion
### Requirement: Phase 1 continuity
The next origin SHALL remain the final Phase 1 floating even if a Phase 2 floating is higher.
#### Scenario: Higher filler
- **WHEN** a retained filler is above the Phase 1 tip
- **THEN** it remains a collision constraint but does not become the next origin
