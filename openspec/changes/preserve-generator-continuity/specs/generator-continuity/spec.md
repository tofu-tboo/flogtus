## ADDED Requirements
### Requirement: Preserve cross-session obstacles
The generator SHALL retain current phase1 and phase2 platforms whose centers are no more than BOT_EXTRA below the main-path checkpoint, and SHALL reinsert the previous result for collision checks during the next generation.
#### Scenario: Previous filler lies below the old window cutoff
- **WHEN** a prior filler remains within the continuity band below the next origin
- **THEN** it remains in the collision grid and prevents overlapping placement
#### Scenario: Previous-only platform is not collected again
- **WHEN** a previous highs platform does not occur in either current phase result
- **THEN** it does not contribute to the new highs or highest
### Requirement: Reuse the fixed grid
The generator SHALL initialize the grid once and keep its window-relative offset across generation sessions.
#### Scenario: Origin moves between sessions
- **WHEN** platform coordinates move and generation runs again
- **THEN** the same grid is cleared and reused, and platforms map to rows from their current coordinates
### Requirement: Collect from phase results
The generator SHALL use the last main-path disk as the collection checkpoint, stop reverse main-path traversal beyond the band, and skip individual out-of-band phase2 results without ending traversal.
#### Scenario: Unsorted phase2 output
- **WHEN** an out-of-band filler precedes an in-band filler
- **THEN** the in-band filler is still retained
#### Scenario: Higher phase2 platform remains a collision constraint
- **WHEN** a retained filler is above the main-path endpoint
- **THEN** it remains in _y_highs, while the final phase1 platform remains _y_highest, the tracker target, and the next origin
### Requirement: Return placed filler platforms
PairGapFiller SHALL return only successfully placed platforms in placement order, including an empty array when none are placed.
#### Scenario: No filler succeeds
- **WHEN** all pairs are skipped or fail placement
- **THEN** the returned platform array is empty
